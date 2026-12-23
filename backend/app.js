const http=require('http'),fs=require('fs'),path=require('path'),crypto=require('crypto'),{execFileSync}=require('child_process');
const projectRoot=path.resolve(__dirname,'..');
try{for(const line of fs.readFileSync(path.join(projectRoot,'.env'),'utf8').split(/\r?\n/)){const i=line.indexOf('=');if(i>0&&!process.env[line.slice(0,i)])process.env[line.slice(0,i)]=line.slice(i+1)}}catch{}
const port=Number(process.env.PORT||3000),secret=process.env.SESSION_SECRET||'local-change-this-secret',mysql='C:\\Program Files\\MySQL\\MySQL Server 8.0\\bin\\mysql.exe';
function q(s){return execFileSync(mysql,['--host='+(process.env.MYSQL_HOST||'127.0.0.1'),'--port='+(process.env.MYSQL_PORT||3307),'--user='+(process.env.MYSQL_USER||'root'),'--batch','--raw','--skip-column-names',(process.env.MYSQL_DATABASE||'feedback_demo'),'-e',s],{encoding:'utf8',timeout:10000,windowsHide:true,env:{...process.env,MYSQL_PWD:process.env.MYSQL_PASSWORD||''}}).trim().replace(/\r/g,'')}
function lit(x){return "'"+String(x).replace(/\\/g,'\\\\').replace(/'/g,"\\'").replace(/\n/g,'\\n').replace(/\r/g,'\\r')+"'"}
function sign(p){let b=Buffer.from(JSON.stringify(p)).toString('base64url');return b+'.'+crypto.createHmac('sha256',secret).update(b).digest('base64url')}
function sess(req){try{let t=(req.headers.cookie||'').match(/sid=([^;]+)/)[1],[b,m]=t.split('.');if(crypto.createHmac('sha256',secret).update(b).digest('base64url')!==m)return null;let x=JSON.parse(Buffer.from(b,'base64url'));return x.exp>Date.now()?x:null}catch{return null}}
function json(res,status,x){res.writeHead(status,{'content-type':'application/json','cache-control':'no-store','x-content-type-options':'nosniff'});res.end(JSON.stringify(x))}
function data(req){return new Promise((ok,no)=>{let s='';req.on('data',x=>s+=x);req.on('end',()=>{try{ok(JSON.parse(s||'{}'))}catch{no(Error())}})})}
const server=http.createServer(async(req,res)=>{try{let url=new URL(req.url,'http://local'),p=url.pathname;if(p==='/'){res.writeHead(200,{'content-type':'text/html; charset=utf-8'});return res.end(fs.readFileSync(path.join(projectRoot,'frontend','public','index.html')))}if(p==='/health'){q(`SELECT 1
`);return json(res,200,{status:'ok',database:'connected'})}
if(p==='/api/login'&&req.method==='POST'){let b=await data(req),r=q(`SELECT user_id, role_name, display_name,
password_hash, active
FROM user_account
JOIN app_role
USING
(
  role_id
)
WHERE email =
`+lit(String(b.email||'').toLowerCase())).split('\t');let [salt,hex]=(r[3]||'').split(':');let test=salt?crypto.scryptSync(String(b.password||''),salt,64).toString('hex'):'';if(!hex||r[4]!=='1'||!crypto.timingSafeEqual(Buffer.from(test),Buffer.from(hex)))return json(res,401,{error:'Email or password is incorrect.'});let csrf=crypto.randomBytes(16).toString('hex');res.setHeader('Set-Cookie','sid='+sign({id:+r[0],role:r[1],csrf,exp:Date.now()+14400000})+'; HttpOnly; SameSite=Strict; Path=/; Max-Age=14400');return json(res,200,{name:r[2],role:r[1],csrf})}
let s=sess(req);if(p==='/api/logout'){if(!s)return json(res,401,{error:'Please sign in.'});if(req.headers['x-csrf-token']!==s.csrf)return json(res,403,{error:'Session check failed.'});res.setHeader('Set-Cookie','sid=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0');return json(res,200,{ok:true})}if(!s)return json(res,401,{error:'Please sign in.'});if(req.method==='POST'&&req.headers['x-csrf-token']!==s.csrf)return json(res,403,{error:'Session check failed.'});
if(p==='/api/tasks'&&s.role==='Student'){
 let uid=+q(`SELECT student_id
FROM student
WHERE user_id =
`+s.id);
 let sql=`SELECT a.assignment_id, c.course_code, c.title,
u.display_name,
IF(
  fb.feedback_id IS NULL,
  0,
  1
)
, fb.comment,
(
  SELECT rating
  FROM feedback_rating
  WHERE feedback_id = fb.feedback_id AND
  criterion =
  'clarity'
)
,
(
  SELECT rating
  FROM feedback_rating
  WHERE feedback_id = fb.feedback_id AND
  criterion =
  'engagement'
)
,
(
  SELECT rating
  FROM feedback_rating
  WHERE feedback_id = fb.feedback_id AND
  criterion =
  'preparedness'
)
,
(
  SELECT rating
  FROM feedback_rating
  WHERE feedback_id = fb.feedback_id AND
  criterion =
  'helpfulness'
)
, t.term_name, t.feedback_closes
FROM faculty_course a
JOIN faculty f
USING
(
  faculty_id
)
JOIN user_account u
USING
(
  user_id
)
JOIN course c
USING
(
  course_id
)
JOIN academic_term t
USING
(
  term_id
)
LEFT
JOIN feedback fb
ON fb.assignment_id = a.assignment_id AND
fb.student_id =
`+uid+`\nWHERE CURDATE(
)
BETWEEN t.feedback_opens AND t.feedback_closes
ORDER BY c.course_code
`;
 let rows=q(sql).split('\n').filter(Boolean).map(x=>x.split('\t'));return json(res,200,{tasks:rows.map(x=>({id:+x[0],course:x[1]+' / '+x[2],faculty:x[3],submitted:x[4]==='1',comment:x[5]==='NULL'?null:x[5],ratings:{clarity:x[6]==='NULL'?null:+x[6],engagement:x[7]==='NULL'?null:+x[7],preparedness:x[8]==='NULL'?null:+x[8],helpfulness:x[9]==='NULL'?null:+x[9]},term:x[10],feedbackCloses:x[11]}))})}
if(p==='/api/feedback'&&req.method==='POST'&&s.role==='Student'){
 let b=await data(req),ks=['clarity','engagement','preparedness','helpfulness'];
 if(!Number.isInteger(+b.assignmentId)||+b.assignmentId<1||String(b.comment||'').length>500)return json(res,400,{error:'Choose a valid assignment and keep comments under 500 characters.'});if(ks.some(k=>!Number.isInteger(+b.ratings?.[k])||b.ratings[k]<1||b.ratings[k]>5))return json(res,400,{error:'Rate all four criteria from 1 to 5.'});
 let student=+q(`SELECT student_id
FROM student
WHERE user_id =
`+s.id),assignment=+b.assignmentId,existing=q(`SELECT feedback_id
FROM feedback
WHERE student_id =
`+student+`\nAND assignment_id =
`+assignment);
 if(existing){let id=+existing,sql=`START TRANSACTION;
UPDATE feedback SET comment =
`+(b.comment?lit(String(b.comment).slice(0,500)):'NULL')+`\nWHERE feedback_id =
`+id+`;
`;for(let k of ks)sql+=`UPDATE feedback_rating SET rating =
`+(+b.ratings[k])+`\nWHERE feedback_id =
`+id+`\nAND criterion =
`+lit(k)+`;
`;sql+=`COMMIT
`;q(sql);return json(res,200,{message:'Feedback updated.'})}
 let sql=`START TRANSACTION;
INSERT INTO feedback
(
  student_id,
  assignment_id,
  comment
)
VALUES
(
`+student+','+assignment+','+(b.comment?lit(String(b.comment).slice(0,500)):'NULL')+`)
;
SET @fid = LAST_INSERT_ID(
)
;
`;for(let k of ks)sql+=`INSERT INTO feedback_rating
(
  feedback_id,
  criterion,
  rating
)
VALUES
(
  @fid,
`+lit(k)+','+(+b.ratings[k])+`)
;
`;sql+=`COMMIT
`;q(sql);return json(res,201,{message:'Feedback submitted.'})
}
if(p==='/api/analytics'&&['Faculty','Coordinator','Administrator'].includes(s.role)){
 let filters=[];if(s.role==='Faculty'){let f=q(`SELECT faculty_id
FROM faculty
WHERE user_id =
`+s.id);filters.push('faculty_id='+Number(f))}
 if(s.role!=='Faculty')for(const [key,col] of [['faculty','faculty_id'],['course','course_id'],['term','term_id']]){let v=url.searchParams.get(key);if(v){if(!/^\d+$/.test(v))return json(res,400,{error:'Invalid filter.'});filters.push(col+'='+Number(v))}}
 let sql=`SELECT v.assignment_id, v.faculty, v.course_code,
v.course, v.term_name, v.response_count,
IF(
  v.response_count >= 5,
  v.overall_average,
  NULL
)
, v.faculty_id, v.course_id, v.term_id, t.feedback_opens,
t.feedback_closes,
CASE
WHEN CURDATE(
)
< t.feedback_opens
THEN
'Upcoming'
WHEN CURDATE(
)
> t.feedback_closes
THEN
'Closed'
ELSE
'Open'
END
FROM v_assignment_summary v
JOIN academic_term t
USING
(
  term_id
)
`+(filters.length?`WHERE
`+filters.join(`AND
`):'');let rows=q(sql).split('\n').filter(Boolean).map(x=>x.split('\t'));
 let groups=rows.map(x=>({assignmentId:+x[0],faculty:x[1],course:x[2]+' / '+x[3],term:x[4],responses:+x[5],average:x[6]==='NULL'?null:+x[6],suppressed:+x[5]<5,facultyId:+x[7],courseId:+x[8],termId:+x[9],feedbackOpens:x[10],feedbackCloses:x[11],windowStatus:x[12],criteria:+x[5]>=5?q(`SELECT criterion, ROUND(
  AVG(
    rating
  )
  ,
  2
)
FROM feedback_rating r
JOIN feedback fb
USING
(
  feedback_id
)
WHERE fb.assignment_id =
`+Number(x[0])+`\nGROUP BY criterion
`).split('\n').filter(Boolean).map(y=>{let z=y.split('\t');return{name:z[0],average:+z[1]}}):[]}));
 let eligible=groups.filter(g=>!g.suppressed).map(g=>g.assignmentId),trend=[];
 if(eligible.length){let historySql=`WITH feedback_scores AS
(
  SELECT fb.feedback_id,
  fb.assignment_id,
  a.faculty_id,
  DATE(
    fb.submitted_at
  )
  response_date,
  AVG(
    fr.rating
  )
  score,
  AVG(
    IF(
      fr.criterion =
      'clarity'
      ,
      fr.rating,
      NULL
    )
  )
  clarity,
  AVG(
    IF(
      fr.criterion =
      'engagement'
      ,
      fr.rating,
      NULL
    )
  )
  engagement,
  AVG(
    IF(
      fr.criterion =
      'preparedness'
      ,
      fr.rating,
      NULL
    )
  )
  preparedness,
  AVG(
    IF(
      fr.criterion =
      'helpfulness'
      ,
      fr.rating,
      NULL
    )
  )
  helpfulness
  FROM feedback fb
  JOIN faculty_course a
  USING
  (
    assignment_id
  )
  JOIN feedback_rating fr
  USING
  (
    feedback_id
  )
  WHERE fb.assignment_id IN
  (
`+eligible.join(',')+`)
GROUP BY fb.feedback_id, fb.assignment_id,
a.faculty_id, DATE(
  fb.submitted_at
)
)
, daily AS
(
  SELECT assignment_id,
  faculty_id,
  response_date,
  COUNT(
    *
  )
  response_count,
  SUM(
    score
  )
  score_sum,
  SUM(
    clarity
  )
  clarity_sum,
  SUM(
    engagement
  )
  engagement_sum,
  SUM(
    preparedness
  )
  preparedness_sum,
  SUM(
    helpfulness
  )
  helpfulness_sum
  FROM feedback_scores
  GROUP BY assignment_id,
  faculty_id,
  response_date
)
, rolling AS
(
  SELECT assignment_id,
  faculty_id,
  response_date,
  SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  responses,
  SUM(
    score_sum
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  / SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  average,
  SUM(
    clarity_sum
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  / SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  clarity,
  SUM(
    engagement_sum
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  / SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  engagement,
  SUM(
    preparedness_sum
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  / SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  preparedness,
  SUM(
    helpfulness_sum
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  / SUM(
    response_count
  )
  OVER
  (
    PARTITION BY assignment_id
    ORDER BY response_date ROWS
    UNBOUNDED PRECEDING
  )
  helpfulness
  FROM daily
)
SELECT assignment_id, faculty_id, response_date,
responses, ROUND(
  average,
  2
)
, ROUND(
  clarity,
  2
)
, ROUND(
  engagement,
  2
)
, ROUND(
  preparedness,
  2
)
, ROUND(
  helpfulness,
  2
)
FROM rolling
WHERE responses >= 5
ORDER BY assignment_id, response_date
`;trend=q(historySql).split('\n').filter(Boolean).map(x=>{let z=x.split('\t');return{assignmentId:+z[0],facultyId:+z[1],date:z[2],responses:+z[3],average:+z[4],criteria:{clarity:+z[5],engagement:+z[6],preparedness:+z[7],helpfulness:+z[8]}}})}
 return json(res,200,{groups,trend})}
if(p==='/api/reference-data'&&['Coordinator','Administrator'].includes(s.role)){
 let faculty=q(`SELECT f.faculty_id, u.display_name
FROM faculty f
JOIN user_account u
USING
(
  user_id
)
WHERE u.active = 1
ORDER BY u.display_name
`).split('\n').filter(Boolean).map(x=>{let z=x.split('\t');return{id:+z[0],name:z[1]}});
 let courses=q(`SELECT course_id, course_code, title
FROM course
ORDER BY course_code
`).split('\n').filter(Boolean).map(x=>{let z=x.split('\t');return{id:+z[0],code:z[1],title:z[2]}});
 let terms=q(`SELECT term_id, term_name, feedback_opens,
feedback_closes
FROM academic_term
ORDER BY starts_on DESC
`).split('\n').filter(Boolean).map(x=>{let z=x.split('\t');return{id:+z[0],name:z[1],opens:z[2],closes:z[3]}});
 return json(res,200,{faculty,courses,terms})}
if(p==='/api/offerings'&&req.method==='POST'&&['Coordinator','Administrator'].includes(s.role)){
 let b=await data(req),faculty=Number(b.facultyId),course=Number(b.courseId),term=Number(b.termId);
 if(!Number.isSafeInteger(faculty)||faculty<1||!Number.isSafeInteger(course)||course<1||!Number.isSafeInteger(term)||term<1)return json(res,400,{error:'Choose a valid faculty member, course, and academic term.'});
 if(q(`SELECT COUNT(
  *
)
FROM faculty f
JOIN user_account u
USING
(
  user_id
)
WHERE f.faculty_id =
`+faculty+`\nAND u.active = 1
`)==='0'||q(`SELECT COUNT(
  *
)
FROM course
WHERE course_id =
`+course)==='0'||q(`SELECT COUNT(
  *
)
FROM academic_term
WHERE term_id =
`+term)==='0')return json(res,400,{error:'One of the selected records is unavailable.'});
 if(q(`SELECT COUNT(
  *
)
FROM faculty_course
WHERE faculty_id =
`+faculty+`\nAND course_id =
`+course+`\nAND term_id =
`+term)!=='0')return json(res,409,{error:'This course offering already exists.'});
 q(`INSERT INTO faculty_course
(
  faculty_id,
  course_id,
  term_id
)
VALUES
(
`+faculty+','+course+','+term+`)
`);return json(res,201,{ok:true,message:'Course offering assigned. Students can see it during the feedback window.'})}
if(p==='/api/courses'&&req.method==='GET'&&['Coordinator','Administrator'].includes(s.role)){let rows=q(`SELECT course_code, title
FROM course
ORDER BY course_code
`).split('\n').filter(Boolean).map(x=>x.split('\t'));return json(res,200,{courses:rows.map(x=>({code:x[0],title:x[1]}))})}
if(p==='/api/courses'&&req.method==='POST'&&['Coordinator','Administrator'].includes(s.role)){let b=await data(req);if(!/^[A-Z0-9-]{2,20}$/.test(String(b.code||''))||String(b.title||'').trim().length<3)return json(res,400,{error:'Enter a valid course code and title.'});q(`INSERT INTO course
(
  course_code,
  title,
  department
)
VALUES
(
`+lit(b.code)+','+lit(String(b.title).trim())+','+lit(String(b.department||'Computer Science').slice(0,80))+`)
`);return json(res,201,{ok:true,message:'Course created.'})}
return json(res,403,{error:'This role cannot access that resource.'})}catch(e){console.error(e.message);if(e.stderr&&e.stderr.toString().includes('Feedback window is closed'))return json(res,400,{error:'The feedback window is closed.'});json(res,500,{error:'Could not complete the request. Verify the database is running.'})}});
server.listen(port,'127.0.0.1',()=>console.log('http://127.0.0.1:'+port));
