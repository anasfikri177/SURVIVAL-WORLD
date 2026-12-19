import * as THREE from 'https://cdn.jsdelivr.net/npm/three@0.164.1/build/three.module.js';

const $=id=>document.getElementById(id);
const scene=new THREE.Scene();
scene.background=new THREE.Color(0x9ab0a0);
scene.fog=new THREE.FogExp2(0x9ab0a0,.012);
const camera=new THREE.PerspectiveCamera(68,innerWidth/innerHeight,.1,500);
const renderer=new THREE.WebGLRenderer({antialias:true,powerPreference:'high-performance'});
renderer.setPixelRatio(Math.min(devicePixelRatio,innerWidth<700?1.35:1.8));
renderer.setSize(innerWidth,innerHeight);
renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;
renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=1.12;
$('game').prepend(renderer.domElement);
scene.add(new THREE.HemisphereLight(0xc9dfd4,0x35402b,2.0));
const sun=new THREE.DirectionalLight(0xffe5c0,2.4);sun.position.set(-45,75,30);sun.castShadow=true;sun.shadow.mapSize.set(1024,1024);sun.shadow.camera.left=-55;sun.shadow.camera.right=55;sun.shadow.camera.top=55;sun.shadow.camera.bottom=-55;scene.add(sun);

const mat=(color,roughness=1)=>new THREE.MeshStandardMaterial({color,roughness});
const groundMat=mat(0x53684a),barkMat=mat(0x554536),leafMats=[mat(0x294b35),mat(0x355b3c),mat(0x3e6543),mat(0x4b7046)],rockMat=mat(0x77796e),waterMat=new THREE.MeshStandardMaterial({color:0x4d8790,roughness:.22,metalness:.1,transparent:true,opacity:.88});
// Lightweight deterministic rolling terrain: a browser-friendly alternative to a native terrain plugin.
function terrainHeight(x,z){
  return Math.sin(x*.026+Math.sin(z*.018)*.8)*1.15+
    Math.cos(z*.031-x*.009)*.72+
    Math.sin((x+z)*.012)*.48+
    Math.cos(Math.hypot(x+28,z-16)*.035)*.35;
}
const terrainGeometry=new THREE.PlaneGeometry(500,500,150,150);
terrainGeometry.rotateX(-Math.PI/2);
const terrainPositions=terrainGeometry.attributes.position;
for(let i=0;i<terrainPositions.count;i++){
  const x=terrainPositions.getX(i),z=terrainPositions.getZ(i);
  terrainPositions.setY(i,terrainHeight(x,z));
}
terrainGeometry.computeVertexNormals();
const ground=new THREE.Mesh(terrainGeometry,groundMat);ground.receiveShadow=true;scene.add(ground);
const world=new THREE.Group();scene.add(world);
const resources=[];
const obstacles=[];
function tree(x,z,s=1){const g=new THREE.Group();g.position.set(x,terrainHeight(x,z),z);g.scale.setScalar(s);const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.24,.42,5.4,7),barkMat);trunk.position.y=2.7;trunk.castShadow=true;g.add(trunk);for(let i=0;i<3;i++){const crown=new THREE.Mesh(new THREE.ConeGeometry(2.35-i*.42,4.0,7),leafMats[(Math.random()*leafMats.length)|0]);crown.position.y=4.3+i*1.45;crown.rotation.y=i*.5;crown.castShadow=true;g.add(crown)}world.add(g);obstacles.push({x,z,radius:.72*s})}
function rock(x,z,s=1){const m=new THREE.Mesh(new THREE.DodecahedronGeometry(s,0),rockMat);m.position.set(x,terrainHeight(x,z)+s*.55,z);m.rotation.set(Math.random(),Math.random(),Math.random());m.castShadow=true;world.add(m);obstacles.push({x,z,radius:s*.82})}
function node(type,x,z){const group=new THREE.Group();group.position.set(x,terrainHeight(x,z),z);let mesh;if(type==='WOOD'){mesh=new THREE.Mesh(new THREE.CylinderGeometry(.18,.24,1.5,7),barkMat);mesh.rotation.z=Math.PI/2;mesh.position.y=.22}else if(type==='STONE'){mesh=new THREE.Mesh(new THREE.DodecahedronGeometry(.55,0),rockMat);mesh.position.y=.42}else{mesh=new THREE.Mesh(new THREE.SphereGeometry(.42,8,6),mat(0x7e4050));mesh.position.y=.8}mesh.castShadow=true;group.add(mesh);world.add(group);resources.push({type,group,mesh,position:new THREE.Vector3(x,terrainHeight(x,z),z),taken:false})}
for(let i=0;i<210;i++){const a=Math.random()*Math.PI*2,r=12+Math.random()*95;const x=Math.cos(a)*r,z=Math.sin(a)*r;if(Math.hypot(x,z)>11)tree(x,z,.65+Math.random()*.9)}
for(let i=0;i<70;i++){const a=Math.random()*Math.PI*2,r=7+Math.random()*88;rock(Math.cos(a)*r,Math.sin(a)*r,.25+Math.random()*.55)}
for(let i=0;i<34;i++){const a=Math.random()*Math.PI*2,r=5+Math.random()*37;node(i%3===0?'BERRY':i%3===1?'WOOD':'STONE',Math.cos(a)*r,Math.sin(a)*r)}
// Winding river, with a translucent surface and pebble banks.
// Dynamic weather: lightweight rain streaks that follow the survivor.
const rainCount=220,rainPositions=new Float32Array(rainCount*6),rainVelocity=new Float32Array(rainCount);
for(let i=0;i<rainCount;i++){const x=(Math.random()-.5)*42,z=(Math.random()-.5)*42,y=Math.random()*22,k=i*6;rainPositions[k]=x;rainPositions[k+1]=y;rainPositions[k+2]=z;rainPositions[k+3]=x-.12;rainPositions[k+4]=y-.75;rainPositions[k+5]=z-.04;rainVelocity[i]=10+Math.random()*8}
const rainGeometry=new THREE.BufferGeometry();rainGeometry.setAttribute('position',new THREE.BufferAttribute(rainPositions,3));
const rainMaterial=new THREE.LineBasicMaterial({color:0xb9d5df,transparent:true,opacity:.48});
const rain=new THREE.LineSegments(rainGeometry,rainMaterial);rain.visible=false;scene.add(rain);
let weather='clear',weatherTimer=0,weatherBlend=0;
function setWeather(next){if(weather===next)return;weather=next;rain.visible=weather==='rain';toast(weather==='rain'?'Rain is moving into the forest':'The rain has cleared')}
function updateWeather(dt){
 weatherTimer+=dt;if(weatherTimer>105){weatherTimer=0;setWeather(weather==='clear'?'rain':'clear')}
 weatherBlend=THREE.MathUtils.damp(weatherBlend,weather==='rain'?1:0,1.1,dt);
 if(rain.visible){rain.position.set(player.position.x,player.position.y,player.position.z);const p=rainGeometry.attributes.position.array;
  for(let i=0;i<rainCount;i++){const k=i*6;p[k+1]-=rainVelocity[i]*dt;p[k+4]-=rainVelocity[i]*dt;if(p[k+1]<-1){const x=(Math.random()-.5)*42,z=(Math.random()-.5)*42,y=15+Math.random()*9;p[k]=x;p[k+1]=y;p[k+2]=z;p[k+3]=x-.12;p[k+4]=y-.75;p[k+5]=z-.04}}
  rainGeometry.attributes.position.needsUpdate=true;
 }
}
const riverPts=[];for(let i=0;i<9;i++)riverPts.push(new THREE.Vector3(-105+i*27,terrainHeight(-105+i*27,Math.sin(i*.82)*10+18)+.16,Math.sin(i*.82)*10+18));
const riverCurve=new THREE.CatmullRomCurve3(riverPts);const riverSamples=riverCurve.getPoints(120);function nearRiver(){let best=Infinity;for(const p of riverSamples){const d=(p.x-player.position.x)**2+(p.z-player.position.z)**2;if(d<best)best=d}return best<6.5*6.5}const riverGeo=new THREE.BufferGeometry().setFromPoints(riverCurve.getPoints(100));
const riverLine=new THREE.Mesh(new THREE.TubeGeometry(riverCurve,100,3.2,8,false),waterMat);riverLine.position.y=.02;world.add(riverLine);
const waterGlints=[];const glintMat=new THREE.MeshBasicMaterial({color:0xb9e8df,transparent:true,opacity:.42,depthWrite:false});
for(let i=0;i<18;i++){const p=riverCurve.getPoint((i+.35)/18);const glint=new THREE.Mesh(new THREE.SphereGeometry(.075+(i%3)*.025,6,5),glintMat);glint.position.set(p.x,.2+terrainHeight(p.x,p.z),p.z);world.add(glint);waterGlints.push({mesh:glint,phase:i*.73,baseY:glint.position.y})}
for(let i=0;i<18;i++){const p=riverCurve.getPoint(i/18);rock(p.x+4,p.z+3,.35+Math.random()*.45);rock(p.x-4,p.z-3,.3+Math.random()*.4)}
// Distant mountain silhouettes.
for(let i=0;i<18;i++){const a=i/18*Math.PI*2,r=125;const m=new THREE.Mesh(new THREE.ConeGeometry(12+Math.random()*14,30+Math.random()*28,6),mat(0x586b65));m.position.set(Math.cos(a)*r,18,Math.sin(a)*r);m.rotation.y=Math.random();world.add(m)}
// Ambient wildlife: deer roam the forest and flee when the survivor approaches.
const wildlife=[];
const deerBodyMat=mat(0x806348),deerDarkMat=mat(0x46372d),deerEyeMat=mat(0x171512);
function createDeer(x,z){
  const animal=new THREE.Group();animal.position.set(x,terrainHeight(x,z),z);
  const body=new THREE.Mesh(new THREE.CapsuleGeometry(.34,.78,4,7),deerBodyMat);body.rotation.z=Math.PI/2;body.position.y=1.02;body.castShadow=true;animal.add(body);
  const neck=new THREE.Mesh(new THREE.CapsuleGeometry(.16,.42,3,6),deerBodyMat);neck.position.set(0,1.28,-.38);neck.rotation.x=-.45;neck.castShadow=true;animal.add(neck);
  const head=new THREE.Mesh(new THREE.SphereGeometry(.19,8,7),deerBodyMat);head.position.set(0,1.48,-.62);animal.add(head);
  const nose=new THREE.Mesh(new THREE.SphereGeometry(.075,7,6),deerDarkMat);nose.position.set(0,1.43,-.79);animal.add(nose);
  for(const side of [-1,1]){
    const eye=new THREE.Mesh(new THREE.SphereGeometry(.035,6,5),deerEyeMat);eye.position.set(side*.17,1.51,-.66);animal.add(eye);
    for(const zLeg of [-.25,.32]){const leg=new THREE.Mesh(new THREE.CylinderGeometry(.045,.055,.62,6),deerDarkMat);leg.position.set(side*.2,.48,zLeg);leg.castShadow=true;animal.add(leg)}
    const ear=new THREE.Mesh(new THREE.ConeGeometry(.055,.2,5),deerDarkMat);ear.position.set(side*.14,1.67,-.53);ear.rotation.z=side*.35;animal.add(ear);
  }
  world.add(animal);wildlife.push({group:animal,heading:Math.random()*Math.PI*2,turn:0.4+Math.random()*.8,speed:.65+Math.random()*.45,phase:Math.random()*6});
}
for(let i=0;i<7;i++){const a=Math.random()*Math.PI*2,r=22+Math.random()*72;createDeer(Math.cos(a)*r,Math.sin(a)*r)}
function updateWildlife(dt){
  for(const animal of wildlife){
    const g=animal.group,dx=g.position.x-player.position.x,dz=g.position.z-player.position.z,distance=Math.hypot(dx,dz);
    if(distance<8.5&&distance>.01){animal.heading=Math.atan2(dx,dz);animal.speed=4.2}
    else{animal.turn-=dt;if(animal.turn<=0){animal.heading+=(Math.random()-.5)*1.5;animal.turn=1.5+Math.random()*3}animal.speed=.55}
    g.position.x=THREE.MathUtils.clamp(g.position.x+Math.sin(animal.heading)*animal.speed*dt,-115,115);
    g.position.z=THREE.MathUtils.clamp(g.position.z+Math.cos(animal.heading)*animal.speed*dt,-115,115);
    g.position.y=terrainHeight(g.position.x,g.position.z);g.rotation.y=animal.heading;
    animal.phase+=dt*animal.speed*3;
    g.children.forEach((part,index)=>{if([5,6,9,10].includes(index))part.rotation.x=Math.sin(animal.phase+index)*.22});
  }
}
// Survivor model with articulated pivots for procedural character animation.
const player=new THREE.Group();scene.add(player);const skin=mat(0x986e50),cloth=mat(0x34443b),vest=mat(0x252e29),pants=mat(0x30342e),boots=mat(0x171b18);
function capsule(parent,r,h,material,x,y,z){const m=new THREE.Mesh(new THREE.CapsuleGeometry(r,h,4,8),material);m.position.set(x,y,z);m.castShadow=true;parent.add(m);return m}
const torso=capsule(player,.34,1.05,cloth,0,1.15,0);
capsule(player,.24,.58,vest,0,1.28,-.08);
const headRig=new THREE.Group();headRig.position.set(0,2.02,0);player.add(headRig);
const head=new THREE.Mesh(new THREE.SphereGeometry(.25,16,12),skin);headRig.add(head);
const capMat=mat(0x303c32),darkFace=mat(0x211d19),eyeMat=mat(0x171512),gearMat=mat(0x8a7957);
const cap=new THREE.Mesh(new THREE.CylinderGeometry(.24,.25,.13,12),capMat);cap.position.y=.23;headRig.add(cap);
const brim=new THREE.Mesh(new THREE.BoxGeometry(.28,.035,.2),capMat);brim.position.set(0,.17,-.2);headRig.add(brim);
for(const side of [-1,1]){
  const eye=new THREE.Mesh(new THREE.SphereGeometry(.025,8,6),eyeMat);eye.position.set(side*.09,.015,-.226);headRig.add(eye);
  const ear=new THREE.Mesh(new THREE.SphereGeometry(.055,8,6),skin);ear.position.set(side*.245,-.015,0);headRig.add(ear);
}
const nose=new THREE.Mesh(new THREE.SphereGeometry(.045,8,6),skin);nose.scale.set(.75,1,.8);nose.position.set(0,-.045,-.245);headRig.add(nose);
const collar=new THREE.Mesh(new THREE.TorusGeometry(.19,.055,6,12),vest);collar.rotation.x=Math.PI/2;collar.position.y=1.78;player.add(collar);
const belt=new THREE.Mesh(new THREE.BoxGeometry(.58,.09,.39),gearMat);belt.position.set(0,.77,0);player.add(belt);
const buckle=new THREE.Mesh(new THREE.BoxGeometry(.12,.1,.035),mat(0x292b25));buckle.position.set(0,.77,-.21);player.add(buckle);
const chestStrap=new THREE.Mesh(new THREE.BoxGeometry(.075,.68,.045),gearMat);chestStrap.position.set(.13,1.32,-.22);chestStrap.rotation.z=-.18;player.add(chestStrap);
const pouch=new THREE.Mesh(new THREE.BoxGeometry(.18,.2,.13),gearMat);pouch.position.set(-.28,1.0,-.08);player.add(pouch);
const limbPivots={arms:[],legs:[]};
for(const side of [-1,1]){
  const arm=new THREE.Group();arm.position.set(side*.38,1.72,0);player.add(arm);
  capsule(arm,.105,.62,cloth,0,-.34,0);
  const shoulder=new THREE.Mesh(new THREE.SphereGeometry(.145,10,8),vest);shoulder.position.y=-.06;arm.add(shoulder);
  const glove=capsule(arm,.078,.14,boots,0,-.68,-.015);
  limbPivots.arms.push({pivot:arm,side});
  const leg=new THREE.Group();leg.position.set(side*.15,.72,0);player.add(leg);
  capsule(leg,.12,.58,pants,0,-.28,0);
  const knee=new THREE.Mesh(new THREE.SphereGeometry(.13,8,6),vest);knee.position.set(0,-.42,-.015);leg.add(knee);
  capsule(leg,.14,.18,boots,0,-.62,.06);
  limbPivots.legs.push({pivot:leg,side});
}
const backpack=new THREE.Mesh(new THREE.BoxGeometry(.48,.65,.24),mat(0x62543a));backpack.position.set(0,1.35,.27);player.add(backpack);
player.userData.animTime=0;player.userData.actionTime=0;player.userData.moveBlend=0;player.userData.actionKind='collect';player.userData.wasAirborne=false;
function playCharacterAction(kind='collect'){player.userData.actionTime=kind==='drink'?1.15:kind==='heal'?.9:.7;player.userData.actionKind=kind}
function updateCharacterAnimation(dt,moving){
  const u=player.userData;
  u.animTime+=dt*(keys.ShiftLeft?11.5:8.2);
  u.moveBlend=THREE.MathUtils.damp(u.moveBlend,moving?1:0, moving?10:8,dt);
  const t=u.animTime,air=!!u.airborne,blend=u.moveBlend;
  const sprint=keys.ShiftLeft?1:0;
  const gait=Math.sin(t)*(0.48+sprint*.2)*blend;
  const opposite=Math.sin(t+Math.PI);
  limbPivots.legs[0].pivot.rotation.x=air?-.72:gait;
  limbPivots.legs[1].pivot.rotation.x=air?-.72:opposite*(0.48+sprint*.2)*blend;
  limbPivots.arms[0].pivot.rotation.x=air?.8:-gait*.72;
  limbPivots.arms[1].pivot.rotation.x=air?.8:-opposite*.72*blend;
  limbPivots.arms[0].pivot.rotation.z=THREE.MathUtils.damp(limbPivots.arms[0].pivot.rotation.z,0,8,dt);
  limbPivots.arms[1].pivot.rotation.z=THREE.MathUtils.damp(limbPivots.arms[1].pivot.rotation.z,0,8,dt);
  const breathing=Math.sin(t*.9)*.012*(1-blend);
  torso.scale.y=1+breathing;
  torso.rotation.x=THREE.MathUtils.damp(torso.rotation.x,air?-.12:(moving?(sprint?-.1:-.045):0),7,dt);
  torso.rotation.z=THREE.MathUtils.damp(torso.rotation.z,moving?-Math.sin(player.rotation.y)*.025:0,7,dt);
  headRig.rotation.x=Math.sin(t*.55)*.018+(air?-.08:0);
  headRig.rotation.y=Math.sin(t*.35)*.025;
  const bob=air?0:Math.abs(Math.sin(t*2))*.045*blend;
  torso.position.y=1.15+bob+breathing;
  if(u.actionTime>0){
    u.actionTime=Math.max(0,u.actionTime-dt);
    const k=1-u.actionTime/(u.actionKind==='heal'?.9:.7);
    const reach=Math.sin(Math.min(1,k*2)*Math.PI*.5);
    const targetArm=u.actionKind==='drink'?-1.72:u.actionKind==='heal'?-1.45:-1.1;
    limbPivots.arms[0].pivot.rotation.x=THREE.MathUtils.lerp(limbPivots.arms[0].pivot.rotation.x,targetArm,reach);
    if(u.actionKind==='heal')limbPivots.arms[1].pivot.rotation.x=THREE.MathUtils.lerp(limbPivots.arms[1].pivot.rotation.x,-.85,reach);
    if(u.actionKind==='drink'){headRig.rotation.x=THREE.MathUtils.lerp(headRig.rotation.x,-.22,reach);torso.rotation.x=THREE.MathUtils.lerp(torso.rotation.x,-.08,reach)}
  }
  if(u.wasAirborne&&!air){u.landingTime=.22}
  u.wasAirborne=air;
  if(u.landingTime>0){u.landingTime=Math.max(0,u.landingTime-dt);const squash=Math.sin((u.landingTime/.22)*Math.PI)*.08;torso.scale.y=1-squash}
}
const cameraPivot=new THREE.Object3D();scene.add(cameraPivot);let yaw=0,pitch=-.18,firstPerson=false;
const inventory={WOOD:0,STONE:0,BERRY:0,MEAT:0,HIDE:0,BANDAGE:0,CAMPFIRE:0,SHELTER:0};
const campfires=[];
const shelters=[];
let warmth=100;
function createShelter(x,z){
  const group=new THREE.Group();group.position.set(x,terrainHeight(x,z),z);
  const wood=mat(0x624a32),thatch=mat(0x756044);
  for(const side of [-1,1]){const post=new THREE.Mesh(new THREE.CylinderGeometry(.09,.12,2.25,6),wood);post.position.set(side*.95,1.05,0);post.castShadow=true;group.add(post)}
  const ridge=new THREE.Mesh(new THREE.CylinderGeometry(.08,.1,2.65,6),wood);ridge.rotation.z=Math.PI/2;ridge.position.set(0,2.1,0);group.add(ridge);
  const roof=new THREE.Mesh(new THREE.BoxGeometry(2.8,.16,2.25),thatch);roof.position.set(0,1.95,-.12);roof.rotation.x=-.38;roof.castShadow=true;roof.receiveShadow=true;group.add(roof);
  const back=new THREE.Mesh(new THREE.BoxGeometry(2.65,1.9,.12),wood);back.position.set(0,.95,-1.02);group.add(back);
  world.add(group);shelters.push({group,x,z});return group;
}
function createCampfire(x,z){
  const group=new THREE.Group();group.position.set(x,terrainHeight(x,z),z);
  const logMat=mat(0x493629),emberMat=new THREE.MeshStandardMaterial({color:0xff6b22,emissive:0xff3b08,emissiveIntensity:2.2,roughness:.8});
  for(let i=0;i<3;i++){const log=new THREE.Mesh(new THREE.CylinderGeometry(.09,.11,1.05,7),logMat);log.rotation.z=Math.PI/2;log.rotation.y=i*Math.PI/3;log.position.y=.12;log.castShadow=true;group.add(log)}
  const flame=new THREE.Mesh(new THREE.ConeGeometry(.24,.82,7),emberMat);flame.position.y=.58;group.add(flame);
  const glow=new THREE.PointLight(0xff8a42,1.35,9,2);glow.position.y=.75;group.add(glow);
  world.add(group);campfires.push({group,x,z});return group;
}
function craftShelter(){
  if(inventory.WOOD<10||inventory.STONE<6){toast('Need 10 wood and 6 stone');return}
  inventory.WOOD-=10;inventory.STONE-=6;inventory.SHELTER++;toast('Lean-to shelter kit crafted');inventoryUI();saveGame();
}
function placeShelter(){
  if(inventory.SHELTER<1){toast('Craft a shelter kit first');return}
  if(shelters.length>=8){toast('Shelter limit reached');return}
  const x=THREE.MathUtils.clamp(player.position.x+Math.sin(player.rotation.y)*3.5,-112,112);
  const z=THREE.MathUtils.clamp(player.position.z+Math.cos(player.rotation.y)*3.5,-112,112);
  createShelter(x,z);inventory.SHELTER--;toast('Shelter built · stay dry and warm');inventoryUI();saveGame();
}
function craftBandage(){
  if(inventory.BERRY<3){toast('Need 3 berries for a bandage');return}
  inventory.BERRY-=3;inventory.BANDAGE++;toast('Bandage crafted');inventoryUI();saveGame();
}
function useBandage(){
  if(inventory.BANDAGE<1){toast('No bandages — craft one with 3 berries');return}
  if(health>=100){toast('Health is already full');return}
  inventory.BANDAGE--;health=Math.min(100,health+35);toast('Bandage used · +35 health');inventoryUI();updateHud();saveGame();
}
function placeCampfire(){
  if(inventory.CAMPFIRE<1){toast('Craft a campfire kit first');return}
  const x=THREE.MathUtils.clamp(player.position.x+Math.sin(player.rotation.y)*2.2,-115,115);
  const z=THREE.MathUtils.clamp(player.position.z+Math.cos(player.rotation.y)*2.2,-115,115);
  createCampfire(x,z);inventory.CAMPFIRE--;toast('Campfire placed');inventoryUI();saveGame();
}let health=100,hunger=100,thirst=100,stamina=100,clock=8*60,toastTimer=0,exhaustionNotified=false;
const keys={};let moveTouch={forward:false,back:false,left:false,right:false};let pointerLocked=false;
function toast(s){$('toast').textContent=s;$('toast').classList.add('show');toastTimer=2.2}
function updateHud(){for(const [k,v] of Object.entries({health,hunger,thirst,stamina,warmth})){$(k+'-bar').style.width=Math.max(0,v)+'%';$(k+'-value').textContent=Math.round(v)}$('clock').textContent=String(Math.floor(clock/60)%24).padStart(2,'0')+':'+String(Math.floor(clock%60)).padStart(2,'0');$('coords').textContent='SECTOR 01 · '+String(Math.round(player.position.x)).padStart(3,'0')+' / '+String(Math.round(player.position.z)).padStart(3,'0')}
function inventoryUI(){$('items').innerHTML=Object.entries(inventory).map(([k,v])=>'<div class="item"><span>'+k+'</span><b>'+v+'</b></div>').join('')}
const SAVE_KEY='survival-world-browser-save-v1';
let saveClock=0;
function saveGame(){
  try{
    const data={version:1,position:{x:player.position.x,z:player.position.z},inventory:{...inventory},health,hunger,thirst,stamina,clock,firstPerson,
      collected:resources.map((r,index)=>r.taken?index:-1).filter(index=>index>=0),campfires:campfires.map(c=>({x:c.x,z:c.z})),shelters:shelters.map(s=>({x:s.x,z:s.z})),deerHarvested:wildlife.map((a,index)=>a.harvested?index:-1).filter(index=>index>=0),warmth};
    localStorage.setItem(SAVE_KEY,JSON.stringify(data));
    return true;
  }catch(error){console.warn('SURVIVAL WORLD: save unavailable',error);return false}
}
function loadGame(){
  try{
    const raw=localStorage.getItem(SAVE_KEY);if(!raw)return false;
    const data=JSON.parse(raw);if(!data||data.version!==1)return false;
    if(data.position&&Number.isFinite(data.position.x)&&Number.isFinite(data.position.z)){
      player.position.set(THREE.MathUtils.clamp(data.position.x,-115,115),0,THREE.MathUtils.clamp(data.position.z,-115,115));
      player.position.y=terrainHeight(player.position.x,player.position.z);
    }
    for(const key of Object.keys(inventory))if(Number.isFinite(data.inventory?.[key]))inventory[key]=Math.max(0,Math.floor(data.inventory[key]));
    health=Number.isFinite(data.health)?THREE.MathUtils.clamp(data.health,0,100):health;
    hunger=Number.isFinite(data.hunger)?THREE.MathUtils.clamp(data.hunger,0,100):hunger;
    thirst=Number.isFinite(data.thirst)?THREE.MathUtils.clamp(data.thirst,0,100):thirst;
    stamina=Number.isFinite(data.stamina)?THREE.MathUtils.clamp(data.stamina,0,100):stamina;
    warmth=Number.isFinite(data.warmth)?THREE.MathUtils.clamp(data.warmth,0,100):warmth;
    if(Number.isFinite(data.clock))clock=((data.clock%1440)+1440)%1440;
    if(typeof data.firstPerson==='boolean')firstPerson=data.firstPerson;
    if(Array.isArray(data.collected))for(const index of data.collected){if(Number.isInteger(index)&&resources[index]){resources[index].taken=true;resources[index].group.visible=false}}
    if(Array.isArray(data.campfires))for(const fire of data.campfires){if(Number.isFinite(fire?.x)&&Number.isFinite(fire?.z)&&campfires.length<20)createCampfire(THREE.MathUtils.clamp(fire.x,-115,115),THREE.MathUtils.clamp(fire.z,-115,115))}
    if(Array.isArray(data.shelters))for(const shelter of data.shelters){if(Number.isFinite(shelter?.x)&&Number.isFinite(shelter?.z)&&shelters.length<8)createShelter(THREE.MathUtils.clamp(shelter.x,-115,115),THREE.MathUtils.clamp(shelter.z,-115,115))}
    if(Array.isArray(data.deerHarvested))for(const index of data.deerHarvested){if(Number.isInteger(index)&&wildlife[index]){wildlife[index].harvested=true;wildlife[index].group.visible=false}}
    return true;
  }catch(error){console.warn('SURVIVAL WORLD: save could not be loaded',error);return false}
}
function nearResource(){let best=null,dist=3.2;for(const r of resources){if(r.taken)continue;const d=player.position.distanceTo(r.position);if(d<dist){dist=d;best=r}}return best}
function nearDeer(){let best=null,dist=2.8;for(const a of wildlife){if(a.harvested)continue;const d=Math.hypot(a.group.position.x-player.position.x,a.group.position.z-player.position.z);if(d<dist){dist=d;best=a}}return best}
function hunt(){const animal=nearDeer();if(!animal){toast('Get closer to a deer');return}animal.harvested=true;animal.group.visible=false;inventory.MEAT+=2;inventory.HIDE+=1;playCharacterAction('collect');toast('Deer harvested · +2 meat · +1 hide');inventoryUI();saveGame()}
function eatMeat(){if(inventory.MEAT<1){toast('No raw meat in your pack');return}if(hunger>=100){toast('You are not hungry');return}inventory.MEAT--;hunger=Math.min(100,hunger+32);toast('Raw meat eaten · +32 hunger');inventoryUI();updateHud();saveGame()}
function collect(){if(nearRiver()){if(thirst>=100){toast('You are not thirsty');return}playCharacterAction('drink');thirst=Math.min(100,thirst+38);toast('Fresh water · +38 thirst');updateHud();saveGame();return}const animal=nearDeer();if(animal){hunt();return}playCharacterAction('collect');const r=nearResource();if(!r){toast('No resources nearby');return}r.taken=true;r.group.visible=false;inventory[r.type]=(inventory[r.type]||0)+1;if(r.type==='BERRY')hunger=Math.min(100,hunger+8);toast(r.type+' collected');inventoryUI();updateHud();saveGame()}
function craft(){if(inventory.WOOD<5||inventory.STONE<3){toast('Need 5 wood and 3 stone');return}inventory.WOOD-=5;inventory.STONE-=3;inventory.CAMPFIRE++;toast('Campfire kit crafted');inventoryUI();saveGame()}
function toggleInventory(){const p=$('inventory');p.classList.toggle('hidden');inventoryUI()}
$('inventory-toggle').onclick=toggleInventory;$('close-inventory').onclick=toggleInventory;$('craft-button').onclick=craft;$('bandage-button').onclick=craftBandage;$('use-bandage-button').onclick=useBandage;$('place-fire-button').onclick=placeCampfire;$('craft-shelter-button').onclick=craftShelter;$('place-shelter-button').onclick=placeShelter;$('eat-meat-button').onclick=eatMeat;$('mobile-collect').onclick=collect;$('mobile-jump').onclick=()=>{if(player.position.y<.03)player.userData.jump=5};$('mobile-heal').onclick=useBandage;
document.addEventListener('keydown',e=>{keys[e.code]=true;if(e.code==='KeyE')collect();if(e.code==='KeyQ')hunt();if(e.code==='KeyI')toggleInventory();if(e.code==='KeyC')craft();if(e.code==='KeyH')useBandage();if(e.code==='KeyF')placeCampfire();if(e.code==='KeyV')firstPerson=!firstPerson;if(e.code==='Space'&&player.position.y<.03)player.userData.jump=5});
document.addEventListener('keyup',e=>keys[e.code]=false);
renderer.domElement.addEventListener('click',()=>{if(innerWidth>700&&!pointerLocked)renderer.domElement.requestPointerLock?.()});
document.addEventListener('pointerlockchange',()=>pointerLocked=document.pointerLockElement===renderer.domElement);
document.addEventListener('mousemove',e=>{if(pointerLocked){yaw-=e.movementX*.0022;pitch=Math.max(-.9,Math.min(.45,pitch-e.movementY*.0018))}});
let touchLook=null;renderer.domElement.addEventListener('touchstart',e=>{if(e.touches.length===1&&e.touches[0].clientX>innerWidth*.38)touchLook={x:e.touches[0].clientX,y:e.touches[0].clientY}},{passive:true});
renderer.domElement.addEventListener('touchmove',e=>{if(!touchLook)return;const t=[...e.touches].find(v=>v.clientX>innerWidth*.38);if(t){yaw-=(t.clientX-touchLook.x)*.006;pitch=Math.max(-.9,Math.min(.45,pitch-(t.clientY-touchLook.y)*.004));touchLook={x:t.clientX,y:t.clientY}}},{passive:true});
renderer.domElement.addEventListener('touchend',()=>touchLook=null);
document.querySelectorAll('[data-move]').forEach(b=>{const k=b.dataset.move;const on=()=>moveTouch[k]=true,off=()=>moveTouch[k]=false;b.addEventListener('pointerdown',on);b.addEventListener('pointerup',off);b.addEventListener('pointerleave',off);b.addEventListener('pointercancel',off)});
let previous=performance.now(),survivalTick=0;
function animate(now){requestAnimationFrame(animate);const dt=Math.min((now-previous)/1000,.05);previous=now;clock=(clock+dt*1.2)%(24*60);survivalTick+=dt;saveClock+=dt;if(saveClock>=8){saveClock=0;saveGame()}
const forward=Number(keys.KeyW||keys.ArrowUp||moveTouch.forward)-Number(keys.KeyS||keys.ArrowDown||moveTouch.back),side=Number(keys.KeyD||keys.ArrowRight||moveTouch.right)-Number(keys.KeyA||keys.ArrowLeft||moveTouch.left);
const dir=new THREE.Vector3(side,0,-forward);if(dir.lengthSq()>0){dir.normalize().applyAxisAngle(new THREE.Vector3(0,1,0),yaw);const sprinting=!!keys.ShiftLeft&&stamina>1;const speed=(sprinting?7.4:4.4);const step=dir.multiplyScalar(speed*dt);const nextX=player.position.x+step.x,nextZ=player.position.z+step.z;const blocked=(x,z)=>obstacles.some(o=>Math.hypot(x-o.x,z-o.z)<o.radius+.42);if(!blocked(nextX,player.position.z))player.position.x=nextX;if(!blocked(player.position.x,nextZ))player.position.z=nextZ;player.rotation.y=Math.atan2(dir.x,dir.z)}
const groundY=terrainHeight(player.position.x,player.position.z);if(player.userData.jump&&!player.userData.airborne){player.userData.vy=player.userData.jump;player.userData.jump=0;player.userData.airborne=true}if(player.userData.airborne){player.userData.vy=(player.userData.vy||0)-13*dt;player.position.y+=player.userData.vy*dt;if(player.position.y<=groundY){player.position.y=groundY;player.userData.vy=0;player.userData.airborne=false}}if(!player.userData.airborne)player.position.y=groundY;cameraPivot.position.set(player.position.x,player.position.y+(firstPerson?1.88:1.55),player.position.z);const distance=firstPerson?.08:7.8;const cameraTarget=new THREE.Vector3(cameraPivot.position.x+Math.sin(yaw)*distance,cameraPivot.position.y+(firstPerson?0:2.35+Math.sin(pitch)*2.0),cameraPivot.position.z+Math.cos(yaw)*distance);camera.position.lerp(cameraTarget,1-Math.exp(-dt*9));camera.lookAt(cameraPivot.position.x,cameraPivot.position.y+(firstPerson?0:0.35),cameraPivot.position.z);
const isMoving=dir.lengthSq()>0;const sprintingNow=isMoving&&!!keys.ShiftLeft&&stamina>1;
if(sprintingNow){stamina=Math.max(0,stamina-23*dt);if(stamina===0&&!exhaustionNotified){toast('Exhausted — catch your breath');exhaustionNotified=true}}
else{stamina=Math.min(100,stamina+16*dt);if(stamina>25)exhaustionNotified=false}
updateCharacterAnimation(dt,isMoving);
updateWildlife(dt);
updateWeather(dt);
for(const glint of waterGlints){glint.phase+=dt*1.8;glint.mesh.position.y=glint.baseY+Math.sin(glint.phase)*.045;glint.mesh.scale.x=.7+(.5+.5*Math.sin(glint.phase*1.4))*.8;glint.mesh.material.opacity=.2+(.5+.5*Math.sin(glint.phase))*.32}
if(survivalTick>1){
  hunger=Math.max(0,hunger-.18);thirst=Math.max(0,thirst-.28);
  const hour=clock/60,isNight=hour<6||hour>=19;
  const nearFire=campfires.some(f=>Math.hypot(f.x-player.position.x,f.z-player.position.z)<6);
  const sheltered=shelters.some(s=>Math.hypot(s.x-player.position.x,s.z-player.position.z)<3.2);
  if(isNight||weather==='rain')warmth=Math.max(0,warmth-(isNight?.55:.22));
  else warmth=Math.min(100,warmth+.28);
  if(nearFire)warmth=Math.min(100,warmth+2.4);
  if(sheltered)warmth=Math.min(100,warmth+(weather==='rain'?1.1:.65));
  if(hunger===0||thirst===0)health=Math.max(0,health-.5);
  if(warmth<20)health=Math.max(0,health-.25);
  if(nearFire)health=Math.min(100,health+.25);
  survivalTick=0;updateHud();saveGame()
}
const nearest=nearResource(),atWater=nearRiver(),deerNearby=nearDeer();$('prompt').textContent=atWater?'[ E ] DRINK FRESH WATER':deerNearby?'[ E ] HARVEST DEER':nearest?'[ E ] COLLECT '+nearest.type:'';$('prompt').classList.toggle('show',!!nearest||atWater||deerNearby);
if(toastTimer>0){toastTimer-=dt;if(toastTimer<=0)$('toast').classList.remove('show')}
const daylight=Math.max(.25,Math.sin((clock/1440)*Math.PI*2-Math.PI/2)*.65+.45);$('weather').textContent=weather==='rain'?'RAIN':'CLEAR';sun.intensity=(1.0+daylight*1.8)*(1-weatherBlend*.42);scene.fog.density=.012+weatherBlend*.007;scene.fog.color.setRGB(.20+.32*daylight-weatherBlend*.025,.27+.36*daylight-weatherBlend*.005,.25+.35*daylight);rainMaterial.opacity=.25+weatherBlend*.28;renderer.render(scene,camera)}
loadGame();
addEventListener('pagehide',saveGame);
document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='hidden')saveGame()});
requestAnimationFrame(animate);
addEventListener('resize',()=>{camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight);renderer.setPixelRatio(Math.min(devicePixelRatio,innerWidth<700?1.35:1.8))});
$('loading').classList.add('hidden');$('hud').classList.remove('hidden');updateHud();inventoryUI();toast('Wilderness loaded — find supplies');
