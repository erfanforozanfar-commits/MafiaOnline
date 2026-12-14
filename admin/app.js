import { initializeApp } from "https://www.gstatic.com/firebasejs/11.6.0/firebase-app.js";
import { getAuth, onAuthStateChanged, signInWithEmailAndPassword, signOut } from "https://www.gstatic.com/firebasejs/11.6.0/firebase-auth.js";
import { getFirestore, doc, getDoc, setDoc, serverTimestamp } from "https://www.gstatic.com/firebasejs/11.6.0/firebase-firestore.js";
import { firebaseConfig, ADMIN_UID } from "./firebase-config.js";

const loginPanel=document.querySelector("#loginPanel");
const adminPanel=document.querySelector("#adminPanel");
const loginForm=document.querySelector("#loginForm");
const settingsForm=document.querySelector("#settingsForm");
const loginError=document.querySelector("#loginError");
const saveStatus=document.querySelector("#saveStatus");
const signedInAs=document.querySelector("#signedInAs");
const missingConfig=Object.values(firebaseConfig).some(value=>typeof value!=="string"||value.startsWith("PASTE_"));
let auth,settingsRef,currentUser=null;

function showLogin(message=""){loginPanel.hidden=false;adminPanel.hidden=true;loginError.textContent=message;}
function showAdmin(user){loginPanel.hidden=true;adminPanel.hidden=false;signedInAs.textContent=user.email||"مدیر";}
function setFormValues(data={}) {
 document.querySelector("#appName").value=data.appName??"Mafia Online";
 document.querySelector("#primaryColor").value=data.primaryColor??"#843BE8";
 document.querySelector("#bannerUrl").value=data.bannerUrl??"";
 document.querySelector("#randomGameBannerUrl").value=data.randomGameBannerUrl??"";
 document.querySelector("#friendlyGameBannerUrl").value=data.friendlyGameBannerUrl??"";
 document.querySelector("#gameHistoryBannerUrl").value=data.gameHistoryBannerUrl??"";
 document.querySelector("#watchGameBannerUrl").value=data.watchGameBannerUrl??"";
 document.querySelector("#announcement").value=data.announcement??"";
 document.querySelector("#showShop").checked=data.showShop??true;
 document.querySelector("#showChat").checked=data.showChat??true;
 document.querySelector("#referralInviterRewardCoins").value=data.referralInviterRewardCoins??500;
 document.querySelector("#referralNewUserRewardCoins").value=data.referralNewUserRewardCoins??500;
 document.querySelector("#appEnabled").checked=data.appEnabled??true;
 document.querySelector("#roomsEnabled").checked=data.roomsEnabled??true;
 document.querySelector("#allowRoomCreation").checked=data.allowRoomCreation??true;
 document.querySelector("#allowRoomJoining").checked=data.allowRoomJoining??true;
 ["Home","Game","Chat","Shop"].forEach(key=>{
  const id=key==="Home"?"home":key==="Game"?"game":key==="Chat"?"chat":"shop";
  document.querySelector("#nav"+key+"Label").value=data["nav"+key+"Label"]??({home:"خانه",game:"بازی",chat:"چت",shop:"فروشگاه"}[id]);
  document.querySelector("#nav"+key+"Icon").value=data["nav"+key+"Icon"]??({home:"⌂",game:"♟",chat:"◉",shop:"◇"}[id]);
 });
 renderNavOrder(data.navOrder||"home,game,chat,shop");
 syncDesignPreview();
 pageUiSettings=data.pageUi||{};
 if(!Object.keys(pageUiSettings).length&&data.profileUi)pageUiSettings.profile=data.profileUi;
 activeUiPage=document.querySelector("#uiTargetPage").value;
 const ui=pageUiSettings[activeUiPage]||{};
 applyUiFormValues(ui);
}
function applyUiFormValues(ui={}){
 const uiDefaults={targetPage:activeUiPage,pageTitle:"پروفایل بازیکن",primary:"#843BE8",accent:"#E7B85B",background:"#09070D",cardColor:"#191225",backgroundImage:"",cardRadius:"18",buttonStyle:"gradient",textScale:"1",layout:"cards",showHeader:true,showIdentity:true,showWallet:true,showLevel:true,showGallery:true,showShortcuts:true,showDetails:true,showPrivacy:true,tableStyle:"cards",rowBackground:"#241A32",rowBorder:"#49345E",rowLabelColor:"#BFA4E8",rowValueColor:"#FFFFFF",rowRadius:"12",rowSpacing:"8",rowPadding:"12",rowDivider:true,tableHeader:true,rowLabels:true,editLabel:"ویرایش پروفایل",galleryLabel:"گالری من",privacyLabel:"تنظیمات و حریم خصوصی",shortcutOrder:"edit,gallery,privacy,wallet"};
 Object.entries(uiDefaults).forEach(([key,value])=>{const el=document.querySelector("#ui"+key[0].toUpperCase()+key.slice(1));if(!el)return;if(el.type==="checkbox")el.checked=ui[key]??value;else el.value=ui[key]??value;});
 syncUiPreview();
}
function syncDesignPreview(){
 const name=document.querySelector("#appName").value.trim()||"Mafia Online";
 const color=document.querySelector("#primaryColor").value.trim()||"#843BE8";
 const announcement=document.querySelector("#announcement").value.trim()||"به دنیای مافیا خوش آمدی!";
 const banner=document.querySelector("#bannerUrl").value.trim();
 document.querySelector("#previewName").textContent=name.toUpperCase();
 document.querySelector("#previewAnnouncement").textContent=announcement;
 document.querySelector("#previewName").style.color=color;
 document.querySelector(".preview-mark").style.color=color;
 document.querySelector(".preview-banner").style.borderColor=color;
 document.querySelectorAll(".preview-action b").forEach(el=>el.style.color=color);
 const bannerImage=document.querySelector("#previewBannerImage");
 const bannerFallback=document.querySelector("#previewBanner");
 if(banner){
  bannerImage.src=banner;bannerImage.hidden=false;bannerFallback.hidden=true;
 }else{
  bannerImage.removeAttribute("src");bannerImage.hidden=true;bannerFallback.hidden=false;
 }
 const shop=document.querySelector("#showShop").checked;
 const chat=document.querySelector("#showChat").checked;
 document.querySelector("#previewShop").hidden=!shop;
 document.querySelector("#previewNavShop").hidden=!shop;
 document.querySelector("#previewChat").hidden=!chat;
 document.querySelector("#previewNavChat").hidden=!chat;
 const labels=["Home","Game","Chat","Shop"].map(key=>document.querySelector("#nav"+key+"Label").value.trim());
 document.querySelector("#previewShop").textContent=labels[3]||"فروشگاه";
 document.querySelector("#previewChat").textContent=labels[2]||"چت و دوستان";
}
function setMasterControls(data={}){document.querySelector("#masterAppEnabled").checked=data.appEnabled??true;document.querySelector("#masterRoomsEnabled").checked=data.roomsEnabled??true;document.querySelector("#masterAllowRoomCreation").checked=data.allowRoomCreation??true;document.querySelector("#masterAllowRoomJoining").checked=data.allowRoomJoining??true;document.querySelector("#masterShowChat").checked=data.showChat??true;document.querySelector("#masterShowShop").checked=data.showShop??true;}
let homeEmojiItems=[];
function emojiEscapeText(value){return String(value??"");}
function currentEmojiDraft(){return {emoji:document.querySelector("#emojiGlyph").value.trim()||"✨",label:document.querySelector("#emojiLabel").value.trim(),size:Number(document.querySelector("#emojiSize").value),background:document.querySelector("#emojiBg").value,glow:document.querySelector("#emojiGlow").value,glowStrength:Number(document.querySelector("#emojiGlowStrength").value),visible:document.querySelector("#emojiVisible").checked};}
function updateHomeEmojiPreview(){const d=currentEmojiDraft(),preview=document.querySelector("#homeEmojiPreview"),glyph=document.querySelector("#homeEmojiPreviewGlyph");glyph.textContent=d.emoji;glyph.style.fontSize=d.size+"px";preview.style.background=d.background;preview.style.boxShadow=d.glowStrength?"0 0 "+d.glowStrength+"px "+d.glow:"none";document.querySelector("#homeEmojiPreviewLabel").textContent=d.label||"نمونه ایموجی";}
function renderHomeEmojiCollection(){const root=document.querySelector("#homeEmojiCollection"),count=document.querySelector("#homeEmojiCount");root.replaceChildren();count.textContent=homeEmojiItems.length+" ایموجی";if(!homeEmojiItems.length){const empty=document.createElement("p");empty.className="muted";empty.textContent="هنوز ایموجی‌ای اضافه نشده است.";root.append(empty);return;}homeEmojiItems.forEach((item,index)=>{const card=document.createElement("div");card.className="home-emoji-item";const glyph=document.createElement("span");glyph.textContent=item.emoji;glyph.style.fontSize=Math.min(item.size||32,44)+"px";const label=document.createElement("strong");label.textContent=item.label||"بدون عنوان";const visibility=document.createElement("small");visibility.textContent=item.visible?"فعال":"مخفی";const remove=document.createElement("button");remove.type="button";remove.className="secondary";remove.textContent="حذف";remove.addEventListener("click",()=>{homeEmojiItems.splice(index,1);renderHomeEmojiCollection();});const edit=document.createElement("button");edit.type="button";edit.className="secondary";edit.textContent="ویرایش";edit.addEventListener("click",()=>{document.querySelector("#emojiGlyph").value=item.emoji;document.querySelector("#emojiLabel").value=item.label||"";document.querySelector("#emojiSize").value=String(item.size||32);document.querySelector("#emojiBg").value=item.background||"#241735";document.querySelector("#emojiGlow").value=item.glow||"#A855F7";document.querySelector("#emojiGlowStrength").value=String(item.glowStrength||0);document.querySelector("#emojiVisible").checked=item.visible!==false;updateHomeEmojiPreview();homeEmojiItems.splice(index,1);renderHomeEmojiCollection();});const actions=document.createElement("div");actions.className="actions";actions.append(edit,remove);card.append(glyph,label,visibility,actions);root.append(card);});}
function loadHomeEmojiStudio(data={}){homeEmojiItems=Array.isArray(data.items)?data.items.map(item=>({...item})):[];renderHomeEmojiCollection();}
["emojiGlyph","emojiLabel","emojiSize","emojiBg","emojiGlow","emojiGlowStrength","emojiVisible"].forEach(id=>{const el=document.querySelector("#"+id);el.addEventListener("input",updateHomeEmojiPreview);el.addEventListener("change",updateHomeEmojiPreview);});
document.querySelectorAll("[data-emoji-pick]").forEach(button=>button.addEventListener("click",()=>{document.querySelector("#emojiGlyph").value=button.dataset.emojiPick;updateHomeEmojiPreview();}));
document.querySelector("#addHomeEmojiBtn").addEventListener("click",()=>{const draft=currentEmojiDraft();if(!draft.emoji){document.querySelector("#homeEmojiStatus").textContent="ابتدا یک ایموجی انتخاب کن.";return;}if(homeEmojiItems.length>=40){document.querySelector("#homeEmojiStatus").textContent="حداکثر ۴۰ ایموجی قابل نگهداری است.";return;}homeEmojiItems.push(draft);renderHomeEmojiCollection();document.querySelector("#homeEmojiStatus").textContent="به مجموعه اضافه شد؛ برای ثبت نهایی ذخیره مجموعه را بزن.";});
document.querySelector("#resetHomeEmojiBtn").addEventListener("click",()=>{document.querySelector("#emojiGlyph").value="✨";document.querySelector("#emojiLabel").value="";document.querySelector("#emojiSize").value="32";document.querySelector("#emojiBg").value="#241735";document.querySelector("#emojiGlow").value="#A855F7";document.querySelector("#emojiGlowStrength").value="12";document.querySelector("#emojiVisible").checked=true;updateHomeEmojiPreview();});
document.querySelector("#saveHomeEmojiBtn").addEventListener("click",async()=>{const status=document.querySelector("#homeEmojiStatus");status.textContent="در حال ذخیره مجموعه...";try{await setDoc(settingsRef,{homeEmojiStudio:{items:homeEmojiItems,updatedAt:new Date().toISOString()},updatedAt:serverTimestamp()},{merge:true});status.textContent="مجموعه ایموجی در Firebase ذخیره شد.";}catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}});
document.querySelector("#reloadHomeEmojiBtn").addEventListener("click",async()=>{const status=document.querySelector("#homeEmojiStatus");status.textContent="در حال بارگذاری...";try{const snap=await getDoc(settingsRef),data=snap.exists()?snap.data():{};loadHomeEmojiStudio(data.homeEmojiStudio||{});status.textContent="مجموعه ذخیره‌شده بارگذاری شد.";}catch(error){status.textContent="بارگذاری ناموفق بود: "+error.message;}});
const releaseRepo="erfanforozanfar-commits/MafiaOnline";
let releaseCache=[];
function loadReleaseNotes(data={}){document.querySelector("#releaseNotesTitle").value=data.title||"";document.querySelector("#releaseNotesBody").value=data.body||"";}
async function loadReleaseHistory(){
 const status=document.querySelector("#releasesStatus"),list=document.querySelector("#releaseHistoryList"),select=document.querySelector("#rollbackReleaseSelect"),latest=document.querySelector("#releaseLatestVersion"),date=document.querySelector("#releaseLatestDate"),rollback=document.querySelector("#downloadRollbackBtn");
 status.textContent="در حال دریافت نسخه‌ها از GitHub...";list.replaceChildren();select.replaceChildren();rollback.disabled=true;
 try{
  const response=await fetch("https://api.github.com/repos/"+releaseRepo+"/releases?per_page=30",{headers:{Accept:"application/vnd.github+json"}});
  if(!response.ok)throw new Error("GitHub پاسخ "+response.status+" برگرداند.");
  const releases=await response.json();releaseCache=Array.isArray(releases)?releases.filter(r=>!r.draft):[];
  if(!releaseCache.length){latest.textContent="هنوز منتشر نشده";date.textContent="نسخه‌ای در GitHub Releases وجود ندارد";status.textContent="هنوز نسخه‌ای منتشر نشده است.";select.add(new Option("نسخه‌ای موجود نیست",""));return;}
  latest.textContent=releaseCache[0].tag_name||releaseCache[0].name||"نامشخص";
  date.textContent=releaseCache[0].published_at?new Date(releaseCache[0].published_at).toLocaleString("fa-IR"):"تاریخ انتشار ثبت نشده";
  releaseCache.forEach((release,index)=>{
   const card=document.createElement("article");card.className="release-history-card";
   const heading=document.createElement("strong");heading.textContent=release.name||release.tag_name||"نسخه بدون عنوان";
   const meta=document.createElement("small");meta.textContent=(release.tag_name||"بدون تگ")+" • "+(release.published_at?new Date(release.published_at).toLocaleDateString("fa-IR"):"تاریخ نامشخص");
   const notes=document.createElement("p");notes.textContent=(release.body||"توضیحی برای این نسخه ثبت نشده.").slice(0,700);
   const actions=document.createElement("div");actions.className="actions";
   const pageLink=document.createElement("a");pageLink.className="button-link secondary-link";pageLink.href=release.html_url;pageLink.target="_blank";pageLink.rel="noopener";pageLink.textContent="جزئیات نسخه";
   const asset=(release.assets||[]).find(a=>a.name==="MafiaOnline.apk")||(release.assets||[]).find(a=>/\.apk$/i.test(a.name||""));
   if(asset){const apk=document.createElement("a");apk.className="button-link";apk.href=asset.browser_download_url;apk.textContent=index===0?"دانلود APK":"دانلود / بازگشت";actions.append(apk);const option=new Option((release.tag_name||release.name||"نسخه")+" — "+(release.published_at?new Date(release.published_at).toLocaleDateString("fa-IR"):""),String(index));select.add(option);}
   actions.append(pageLink);card.append(heading,meta,notes,actions);list.append(card);
  });
  status.textContent=releaseCache.length+" نسخه از GitHub دریافت شد.";
  if(select.options.length>0)rollback.disabled=false;else select.add(new Option("فایل APK در نسخه‌ها پیدا نشد",""));
 }catch(error){status.textContent="دریافت تاریخچه ناموفق بود: "+error.message;latest.textContent="نامشخص";date.textContent="اتصال به GitHub برقرار نشد";}
}
document.querySelector("#refreshReleasesBtn").addEventListener("click",loadReleaseHistory);
document.querySelector("#saveReleaseNotesBtn").addEventListener("click",async()=>{
 const status=document.querySelector("#releaseNotesStatus");if(!settingsRef){status.textContent="اتصال Firebase آماده نیست.";return;}
 const title=document.querySelector("#releaseNotesTitle").value.trim(),body=document.querySelector("#releaseNotesBody").value.trim();
 if(!title||!body){status.textContent="عنوان نسخه و شرح تغییرات را وارد کن.";return;}
 status.textContent="در حال ذخیره تاریخچه...";
 try{await setDoc(settingsRef,{releaseManager:{title,body,updatedAt:new Date().toISOString()},updatedAt:serverTimestamp()},{merge:true});status.textContent="تاریخچه تغییرات ذخیره شد.";}
 catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}
});
document.querySelector("#rollbackReleaseSelect").addEventListener("change",event=>{document.querySelector("#downloadRollbackBtn").disabled=event.target.value==="";});
document.querySelector("#downloadRollbackBtn").addEventListener("click",()=>{
 const index=Number(document.querySelector("#rollbackReleaseSelect").value),release=releaseCache[index];if(!release)return;
 const asset=(release.assets||[]).find(a=>a.name==="MafiaOnline.apk")||(release.assets||[]).find(a=>/\.apk$/i.test(a.name||""));
 if(!asset){document.querySelector("#rollbackStatus").textContent="برای این نسخه فایل APK موجود نیست.";return;}
 window.open(asset.browser_download_url,"_blank","noopener");
 document.querySelector("#rollbackStatus").textContent="لینک APK نسخه "+(release.tag_name||release.name)+" باز شد؛ برای بازگشت، فایل را دریافت و دوباره منتشر کن.";
});
async function loadSettings(){const snapshot=await getDoc(settingsRef);const data=snapshot.exists()?snapshot.data():{};setFormValues(data);readNavUi(data.navUi||{});readHomeLayout(data.homeLayout||{});setMasterControls(data);designerLoadPublished(data);loadReleaseNotes(data.releaseManager||{});loadReleaseHistory();loadHomeEmojiStudio(data.homeEmojiStudio||{});}
const homeLayoutDefaults={showHeaderProfile:true,showProfile:false,profilePosition:"top",showTopRules:false,showRulesTile:true,showRoomEntry:true};
function readHomeLayout(data={}){Object.entries(homeLayoutDefaults).forEach(([key,value])=>{const el=document.querySelector("#home"+key[0].toUpperCase()+key.slice(1));if(el){if(el.type==="checkbox")el.checked=data[key]??value;else el.value=data[key]??value;}});}
function collectHomeLayout(){const out={};Object.keys(homeLayoutDefaults).forEach(key=>{const el=document.querySelector("#home"+key[0].toUpperCase()+key.slice(1));out[key]=el.type==="checkbox"?el.checked:el.value;});return out;}
document.querySelector("#saveMasterControlsBtn").addEventListener("click",async()=>{const status=document.querySelector("#masterControlsStatus");status.textContent="در حال ذخیره کنترل‌های سراسری...";const values={appEnabled:document.querySelector("#masterAppEnabled").checked,roomsEnabled:document.querySelector("#masterRoomsEnabled").checked,allowRoomCreation:document.querySelector("#masterAllowRoomCreation").checked,allowRoomJoining:document.querySelector("#masterAllowRoomJoining").checked,showChat:document.querySelector("#masterShowChat").checked,showShop:document.querySelector("#masterShowShop").checked,updatedAt:serverTimestamp()};try{await setDoc(settingsRef,values,{merge:true});status.textContent="همه کنترل‌ها با موفقیت در Firebase ذخیره شدند.";}catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}});
document.querySelector("#reloadMasterControlsBtn").addEventListener("click",async()=>{const status=document.querySelector("#masterControlsStatus");status.textContent="در حال دریافت تنظیمات...";try{const snapshot=await getDoc(settingsRef);setMasterControls(snapshot.exists()?snapshot.data():{});status.textContent="آخرین تنظیمات بارگذاری شد.";}catch(error){status.textContent="بارگذاری ناموفق بود: "+error.message;}});
document.querySelector("#homeLayoutForm").addEventListener("submit",async event=>{event.preventDefault();const status=document.querySelector("#homeLayoutStatus");status.textContent="در حال ذخیره چیدمان...";try{await setDoc(settingsRef,{homeLayout:collectHomeLayout(),updatedAt:serverTimestamp()},{merge:true});status.textContent="چیدمان صفحه خانه ذخیره شد؛ پس از دریافت تنظیمات در اپ اعمال می‌شود.";}catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}});
document.querySelector("#homeLayoutReset").addEventListener("click",()=>readHomeLayout(homeLayoutDefaults));

const navUiDefaults={background:"#100B18",active:"#76509A",activeIcon:"#E7B85B",inactiveIcon:"#B5A5C5",activeText:"#FFFFFF",inactiveText:"#9D90AA",height:"82",barRadius:"28",buttonRadius:"12",iconSize:"24",labelSize:"9",showLabels:true,indicator:true};
function readNavUi(data={}){Object.entries(navUiDefaults).forEach(([key,value])=>{const el=document.querySelector("#navUi"+key[0].toUpperCase()+key.slice(1));if(el){if(el.type==="checkbox")el.checked=data[key]??value;else el.value=data[key]??value;}});syncNavUiPreview();}
function collectNavUi(){const out={};Object.keys(navUiDefaults).forEach(key=>{const el=document.querySelector("#navUi"+key[0].toUpperCase()+key.slice(1));out[key]=el.type==="checkbox"?el.checked:el.value;});return out;}
function syncNavUiPreview(){const d=collectNavUi(),root=document.querySelector("#navUiPreview");if(!root)return;root.style.background=d.background;root.style.borderRadius=Number(d.barRadius)+"px";root.querySelectorAll(".nav-ui-preview-item").forEach((el,i)=>{const active=i===0;el.style.borderRadius=Number(d.buttonRadius)+"px";el.style.background=active?d.active+"44":"transparent";el.style.color=active?d.activeText:d.inactiveText;el.querySelector("b").style.color=active?d.activeIcon:d.inactiveIcon;el.querySelector("b").style.fontSize=Number(d.iconSize)+"px";el.querySelector("span").style.display=d.showLabels?"block":"none";el.querySelector("span").style.fontSize=Number(d.labelSize)+"px";el.querySelector("i").style.display=active&&d.indicator?"block":"none";});}
document.querySelectorAll("#navUiForm input,#navUiForm select").forEach(el=>{el.addEventListener("input",syncNavUiPreview);el.addEventListener("change",syncNavUiPreview);});
document.querySelector("#navUiReset").addEventListener("click",()=>readNavUi(navUiDefaults));
document.querySelector("#navUiForm").addEventListener("submit",async event=>{event.preventDefault();const status=document.querySelector("#navUiStatus"),data=collectNavUi();status.textContent="در حال ذخیره...";try{await setDoc(settingsRef,{navUi:data,updatedAt:serverTimestamp()},{merge:true});status.textContent="طراحی نوار اصلی ذخیره شد.";}catch(error){status.textContent="ذخیره ناموفق بود؛ اتصال پنل را بررسی کن.";}});


async function loadAdminUsers(){
 const status=document.querySelector("#usersStatus"),body=document.querySelector("#usersTableBody"),q=document.querySelector("#userSearch").value.trim();
 if(!currentUser){status.textContent="ابتدا وارد حساب مدیر شوید.";return;}
 status.textContent="در حال دریافت کاربران...";body.innerHTML='<tr><td colspan="8">در حال بارگذاری...</td></tr>';
 try{
  const token=await currentUser.getIdToken(),url=new URL("https://mafia-online-ai.erfanforozanfar.workers.dev/admin/users");
  if(q)url.searchParams.set("q",q);
  const r=await fetch(url,{headers:{Authorization:"Bearer "+token}}),d=await r.json();
  if(!r.ok)throw new Error(d.error||"دریافت اطلاعات ناموفق بود.");
  body.replaceChildren();
  if(!d.users.length)body.innerHTML='<tr><td colspan="8">کاربری پیدا نشد.</td></tr>';
  d.users.forEach(u=>{
   const tr=document.createElement("tr");
   const actionCell=document.createElement("td"),action=document.createElement("button");
   action.type="button";action.className="user-coin-btn";action.textContent="تغییر سکه";
   action.addEventListener("click",()=>adjustUserCoins(u));actionCell.appendChild(action);tr.appendChild(actionCell);
   [(u.firstName+" "+u.lastName).trim()||"—",u.username||"—",u.nickname||"—",u.phone||"—",String(u.coins),u.inviteCode||"—",u.uid].forEach(v=>{const td=document.createElement("td");td.textContent=v;tr.appendChild(td);});
   body.appendChild(tr);
  });
  status.textContent="نمایش "+d.filtered+" کاربر از "+d.total+" حساب"+(d.hasMore?"؛ بیش از ۱۰٬۰۰۰ حساب وجود دارد.":".");
 }catch(e){body.innerHTML='<tr><td colspan="8">دریافت کاربران ناموفق بود.</td></tr>';status.textContent="خطا: "+e.message;}
}


async function adjustUserCoins(user){
 const amountText=window.prompt("مقدار تغییر سکه را وارد کن. برای کم‌کردن عدد منفی بنویس:", "500");
 if(amountText===null)return;
 const delta=Number(amountText);
 if(!Number.isSafeInteger(delta)||delta===0||Math.abs(delta)>100000){window.alert("مقدار باید عدد صحیح غیرصفر و حداکثر ۱۰۰٬۰۰۰ باشد.");return;}
 const reason=window.prompt("دلیل تغییر موجودی را وارد کن:");
 if(reason===null||!reason.trim()){window.alert("ثبت دلیل الزامی است.");return;}
 if(!window.confirm("موجودی این کاربر به میزان "+delta+" سکه تغییر کند؟"))return;
 try{
  const token=await currentUser.getIdToken();
  const r=await fetch("https://mafia-online-ai.erfanforozanfar.workers.dev/admin/users/"+encodeURIComponent(user.uid)+"/coins",{method:"POST",headers:{Authorization:"Bearer "+token,"Content-Type":"application/json"},body:JSON.stringify({delta,reason})});
  const data=await r.json();if(!r.ok)throw new Error(data.error||"تغییر سکه انجام نشد.");
  window.alert("موجودی با موفقیت به‌روزرسانی شد. موجودی جدید: "+data.coins+" سکه");
  await loadAdminUsers();
 }catch(error){window.alert("خطا: "+error.message);}
}

const navKeys=["home","game","chat","shop"];
const navDefaults={home:"خانه",game:"بازی",chat:"چت",shop:"فروشگاه"};
let navOrder=["home","game","chat","shop"];
function renderNavOrder(value){
 const parsed=String(value).split(",").filter(key=>navKeys.includes(key));
 navOrder=[...new Set(parsed),...navKeys.filter(key=>!parsed.includes(key))];
 const host=document.querySelector("#navOrderEditor");host.replaceChildren();
 navOrder.forEach((key,index)=>{
  const row=document.createElement("div");row.className="nav-order-row";
  const label=document.createElement("strong");label.textContent=navDefaults[key];row.appendChild(label);
  const controls=document.createElement("div");
  [["↑",index>0,-1],["↓",index<navOrder.length-1,1]].forEach(([caption,enabled,step])=>{
   const button=document.createElement("button");button.type="button";button.className="secondary";button.textContent=caption;button.disabled=!enabled;
   button.addEventListener("click",()=>{const next=index+step;[navOrder[index],navOrder[next]]=[navOrder[next],navOrder[index]];renderNavOrder(navOrder.join(","));});
   controls.appendChild(button);
  });
  row.appendChild(controls);host.appendChild(row);
 });
}


async function storeRequest(path,method="GET",body=null){
 const token=await currentUser.getIdToken(true);
 const response=await fetch("https://mafia-online-ai.erfanforozanfar.workers.dev"+path,{method,headers:{Authorization:"Bearer "+token,"Content-Type":"application/json"},...(body?{body:JSON.stringify(body)}:{})});
 const data=await response.json();if(!response.ok)throw new Error(data.error||"درخواست فروشگاه ناموفق بود.");return data;
}
function resetStoreForm(){
 document.querySelector("#storeProductForm").reset();document.querySelector("#storeProductId").value="";
 document.querySelector("#storeProductIcon").value="🎁";document.querySelector("#storeProductActive").checked=true;
 document.querySelector("#storeEditorTitle").textContent="افزودن محصول جدید";document.querySelector("#saveStoreProductBtn").textContent="ذخیره محصول";
}
function editStoreProduct(p){
 document.querySelector("#storeProductId").value=p.id;document.querySelector("#storeProductName").value=p.name;
 document.querySelector("#storeProductCategory").value=p.category;document.querySelector("#storeProductPrice").value=p.priceCoins;
 document.querySelector("#storeProductIcon").value=p.icon;document.querySelector("#storeProductDescription").value=p.description;
 document.querySelector("#storeProductImage").value=p.imageUrl;document.querySelector("#storeProductActive").checked=p.active;
 document.querySelector("#storeEditorTitle").textContent="ویرایش محصول";document.querySelector("#saveStoreProductBtn").textContent="ذخیره تغییرات";
 document.querySelector("#page-store").scrollIntoView({behavior:"smooth",block:"start"});
}
async function loadStoreAdmin(){
 const status=document.querySelector("#storeProductStatus"),productsBody=document.querySelector("#storeProductsBody"),purchasesBody=document.querySelector("#storePurchasesBody");
 status.textContent="در حال دریافت اطلاعات فروشگاه...";
 try{
  const [pd,od]=await Promise.all([storeRequest("/admin/store/products"),storeRequest("/admin/store/purchases")]);
  productsBody.replaceChildren();
  if(!pd.products.length)productsBody.innerHTML='<tr><td colspan="5">هنوز محصولی ثبت نشده است.</td></tr>';
  pd.products.forEach(p=>{
   const tr=document.createElement("tr");
   [p.icon+" "+p.name,p.category,String(p.priceCoins)+" سکه",p.active?"فعال":"غیرفعال"].forEach(v=>{const td=document.createElement("td");td.textContent=v;tr.appendChild(td);});
   const td=document.createElement("td"),edit=document.createElement("button");edit.type="button";edit.className="secondary";edit.textContent="ویرایش";edit.addEventListener("click",()=>editStoreProduct(p));td.appendChild(edit);
   if(p.active){const off=document.createElement("button");off.type="button";off.className="user-coin-btn";off.textContent="غیرفعال";off.addEventListener("click",async()=>{if(!confirm("این محصول از فروشگاه پنهان شود؟"))return;try{await storeRequest("/admin/store/products/"+encodeURIComponent(p.id),"DELETE");await loadStoreAdmin();}catch(e){status.textContent="خطا: "+e.message;}});td.appendChild(off);}
   tr.appendChild(td);productsBody.appendChild(tr);
  });
  purchasesBody.replaceChildren();
  if(!od.purchases.length)purchasesBody.innerHTML='<tr><td colspan="5">هنوز خریدی ثبت نشده است.</td></tr>';
  od.purchases.forEach(p=>{const tr=document.createElement("tr");[p.productName,p.uid,String(p.priceCoins)+" سکه",p.createdAt?new Date(p.createdAt).toLocaleString("fa-IR"):"—",p.status==="completed"?"موفق":"—"].forEach(v=>{const td=document.createElement("td");td.textContent=v;tr.appendChild(td);});purchasesBody.appendChild(tr);});
  status.textContent="محصولات و سوابق خرید بروزرسانی شدند.";
 }catch(e){status.textContent="خطا در دریافت فروشگاه: "+e.message;}
}

async function loadCoinTransactions(){
 const status=document.querySelector("#coinTransactionsStatus"),body=document.querySelector("#coinTransactionsBody");
 status.textContent="در حال دریافت سوابق سکه...";body.innerHTML='<tr><td colspan="5">در حال بارگذاری...</td></tr>';
 try{
  const data=await storeRequest("/admin/coin-transactions");
  body.replaceChildren();
  if(!data.transactions.length)body.innerHTML='<tr><td colspan="5">تراکنشی ثبت نشده است.</td></tr>';
  data.transactions.forEach(item=>{
   const tr=document.createElement("tr");
   const type=item.type==="purchase"?"خرید":item.type==="referral"?"دعوت":"تغییر مدیر";
   const delta=(item.delta>0?"+":"")+String(item.delta)+" سکه";
   [type,item.uid,delta,item.reason,item.createdAt?new Date(item.createdAt).toLocaleString("fa-IR"):"—"].forEach(value=>{const td=document.createElement("td");td.textContent=value;tr.appendChild(td);});
   body.appendChild(tr);
  });
  status.textContent="نمایش "+data.transactions.length+" تراکنش از "+data.total+" مورد.";
 }catch(error){body.innerHTML='<tr><td colspan="5">دریافت سوابق ناموفق بود.</td></tr>';status.textContent="خطا: "+error.message;}
}


async function loadAnnouncements(){
 const host=document.querySelector("#announcementsList"),status=document.querySelector("#announcementsListStatus");
 status.textContent="در حال دریافت اطلاعیه‌ها...";host.replaceChildren();
 try{const data=await storeRequest("/admin/announcements");if(!data.announcements.length){host.textContent="هنوز اطلاعیه‌ای ثبت نشده است.";}
  data.announcements.forEach(a=>{const card=document.createElement("article");card.className="admin-announcement-card";
   const title=document.createElement("strong");title.textContent=a.title;const body=document.createElement("p");body.textContent=a.message;
   const meta=document.createElement("small");meta.textContent=(a.active?"فعال":"غیرفعال")+" · "+a.type+" · "+(a.createdAt||"");
   const btn=document.createElement("button");btn.type="button";btn.className="secondary";btn.textContent=a.active?"غیرفعال‌کردن":"فعال‌کردن";
   btn.addEventListener("click",async()=>{try{await storeRequest("/admin/announcements/"+encodeURIComponent(a.id),"PATCH",{active:!a.active});await loadAnnouncements();}catch(e){status.textContent="خطا: "+e.message;}});
   card.append(title,body,meta,btn);host.appendChild(card);
  });status.textContent=data.announcements.length+" اطلاعیه";
 }catch(e){status.textContent="خطا: "+e.message;}
}
async function loadReports(){
 const body=document.querySelector("#reportsBody"),status=document.querySelector("#reportsStatus");
 status.textContent="در حال دریافت گزارش‌ها...";body.replaceChildren();
 try{const data=await storeRequest("/admin/reports");if(!data.reports.length){body.innerHTML='<tr><td colspan="7">گزارشی ثبت نشده است.</td></tr>';}
 data.reports.forEach(r=>{const tr=document.createElement("tr");
  const values=[r.createdAt,r.category,r.reporterUid,r.targetUid,r.details,r.status];
  values.forEach(v=>{const td=document.createElement("td");td.textContent=v||"—";tr.appendChild(td);});
  const action=document.createElement("td"),select=document.createElement("select");
  [["new","جدید"],["reviewing","در حال بررسی"],["resolved","رسیدگی شد"],["rejected","رد شد"]].forEach(([v,l])=>{const o=document.createElement("option");o.value=v;o.textContent=l;select.appendChild(o);});
  select.value=r.status;const note=document.createElement("input");note.placeholder="یادداشت مدیر";note.value=r.adminNote||"";
  const save=document.createElement("button");save.type="button";save.textContent="ثبت";save.addEventListener("click",async()=>{save.disabled=true;try{await storeRequest("/admin/reports/"+encodeURIComponent(r.id),"PATCH",{status:select.value,adminNote:note.value});status.textContent="نتیجه رسیدگی ثبت شد.";await loadReports();}catch(e){status.textContent="خطا: "+e.message;save.disabled=false;}});
  action.append(select,note,save);tr.appendChild(action);body.appendChild(tr);
 });status.textContent=data.reports.length+" گزارش دریافت شد.";
 }catch(e){body.innerHTML='<tr><td colspan="7">دریافت گزارش‌ها ناموفق بود.</td></tr>';status.textContent="خطا: "+e.message;}
}
document.querySelector("#announcementForm").addEventListener("submit",async e=>{e.preventDefault();const status=document.querySelector("#announcementStatus");status.textContent="در حال انتشار...";
 try{await storeRequest("/admin/announcements","POST",{title:document.querySelector("#announcementTitle").value.trim(),message:document.querySelector("#announcementMessage").value.trim(),type:document.querySelector("#announcementType").value,active:document.querySelector("#announcementActive").checked});
 document.querySelector("#announcementForm").reset();document.querySelector("#announcementActive").checked=true;status.textContent="اطلاعیه منتشر شد.";await loadAnnouncements();
 }catch(error){status.textContent="انتشار ناموفق بود: "+error.message;}
});
document.querySelector("#refreshAnnouncementsBtn").addEventListener("click",loadAnnouncements);
document.querySelector("#refreshReportsBtn").addEventListener("click",loadReports);

const pageTitles={overview:"نمای کلی",design:"طراحی برنامه","ui-studio":"استودیوی رابط کاربری","ai-design":"استودیوی هوش مصنوعی",users:"کاربران",rooms:"اتاق‌ها و بازی",moderators:"ناظران",economy:"سکه و VIP",store:"فروشگاه و خریدها",messages:"پیام‌ها و اطلاعیه‌ها",reports:"گزارش تخلفات",analytics:"آمار و گزارش‌ها",releases:"انتشار و به‌روزرسانی","emoji-studio":"سازنده ایموجی هوشمند"};
function filterAdminNavigation(query){
 const q=query.trim().toLocaleLowerCase("fa");let visible=0;
 document.querySelectorAll(".nav-item").forEach(button=>{const match=!q||button.textContent.toLocaleLowerCase("fa").includes(q);button.hidden=!match;if(match)visible++;});
 document.querySelector("#adminSearchStatus").textContent=q?(visible?visible+" بخش پیدا شد. برای ورود روی نام بخش بزن.":"بخشی با این عبارت پیدا نشد."):"برای رفتن سریع به هر بخش، نام آن را جست‌وجو کن.";
}
function openPage(name){
 document.querySelectorAll(".page").forEach(page=>page.classList.toggle("active",page.id==="page-"+name));
 document.querySelectorAll(".nav-item").forEach(button=>button.classList.toggle("active",button.dataset.page===name));
 document.querySelector("#currentPageTitle").textContent=pageTitles[name]||"مدیریت";
 document.querySelector("#adminQuickSearch").value="";filterAdminNavigation("");
 document.querySelector(".admin-layout").classList.remove("sidebar-open");
}
document.querySelector("#adminQuickSearch").addEventListener("input",event=>filterAdminNavigation(event.target.value));
document.querySelector("#clearAdminSearch").addEventListener("click",()=>{document.querySelector("#adminQuickSearch").value="";filterAdminNavigation("");document.querySelector("#adminQuickSearch").focus();});
document.querySelector("#sidebarToggle").addEventListener("click",()=>document.querySelector(".admin-layout").classList.toggle("sidebar-open"));
document.addEventListener("keydown",event=>{
 if((event.ctrlKey||event.metaKey)&&event.key.toLowerCase()==="k"){event.preventDefault();document.querySelector("#adminQuickSearch").focus();}
 if(event.key==="Escape"){document.querySelector("#adminQuickSearch").value="";filterAdminNavigation("");document.querySelector(".admin-layout").classList.remove("sidebar-open");}
});
document.querySelectorAll(".nav-item").forEach(button=>button.addEventListener("click",()=>{openPage(button.dataset.page);if(button.dataset.page==="users")loadAdminUsers();if(button.dataset.page==="store")loadStoreAdmin();if(button.dataset.page==="economy")loadCoinTransactions();}));
document.querySelector("#refreshUsersBtn").addEventListener("click",loadAdminUsers);
document.querySelector("#refreshCoinTransactionsBtn").addEventListener("click",loadCoinTransactions);
 document.querySelector("#refreshStoreBtn").addEventListener("click",loadStoreAdmin);
 document.querySelector("#cancelStoreEditBtn").addEventListener("click",resetStoreForm);
 document.querySelector("#storeProductForm").addEventListener("submit",async event=>{event.preventDefault();const status=document.querySelector("#storeProductStatus"),id=document.querySelector("#storeProductId").value;const priceCoins=Number(document.querySelector("#storeProductPrice").value);if(!Number.isSafeInteger(priceCoins)||priceCoins<1){status.textContent="قیمت سکه معتبر نیست.";return;}const body={name:document.querySelector("#storeProductName").value.trim(),category:document.querySelector("#storeProductCategory").value,priceCoins,icon:document.querySelector("#storeProductIcon").value.trim()||"🎁",description:document.querySelector("#storeProductDescription").value.trim(),imageUrl:document.querySelector("#storeProductImage").value.trim(),active:document.querySelector("#storeProductActive").checked};status.textContent="در حال ذخیره محصول...";try{await storeRequest(id?"/admin/store/products/"+encodeURIComponent(id):"/admin/store/products",id?"PATCH":"POST",body);status.textContent="محصول با موفقیت ذخیره شد.";resetStoreForm();await loadStoreAdmin();}catch(e){status.textContent="ذخیره ناموفق بود: "+e.message;}});
let usersSearchTimer;
document.querySelector("#userSearch").addEventListener("input",()=>{clearTimeout(usersSearchTimer);usersSearchTimer=setTimeout(loadAdminUsers,350);});
document.querySelectorAll("[data-goto]").forEach(button=>button.addEventListener("click",()=>{const name=button.dataset.goto;openPage(name);if(name==="users")loadAdminUsers();if(name==="store")loadStoreAdmin();if(name==="economy")loadCoinTransactions();if(name==="messages")loadAnnouncements();if(name==="reports")loadReports();}));
["appName","primaryColor","announcement","bannerUrl","showShop","showChat","navHomeLabel","navHomeIcon","navGameLabel","navGameIcon","navChatLabel","navChatIcon","navShopLabel","navShopIcon"].forEach(id=>{
 const field=document.querySelector("#"+id);
 field.addEventListener("input",syncDesignPreview);
 field.addEventListener("change",syncDesignPreview);
});
document.querySelectorAll("[data-color]").forEach(button=>button.addEventListener("click",()=>{
 document.querySelector("#primaryColor").value=button.dataset.color;
 syncDesignPreview();
}));
document.querySelector("#previewBannerImage").addEventListener("error",()=>{
 document.querySelector("#previewBannerImage").hidden=true;
 document.querySelector("#previewBanner").hidden=false;
});


let pageUiSettings={};
let activeUiPage="profile";
function collectUiSettings(){
 const keys=["targetPage","pageTitle","primary","accent","background","cardColor","backgroundImage","cardRadius","buttonStyle","textScale","layout","showHeader","showIdentity","showWallet","showLevel","showGallery","showShortcuts","showDetails","showPrivacy","tableStyle","rowBackground","rowBorder","rowLabelColor","rowValueColor","rowRadius","rowSpacing","rowPadding","rowDivider","tableHeader","rowLabels","editLabel","galleryLabel","privacyLabel","shortcutOrder"];
 const data={};keys.forEach(key=>{const el=document.querySelector("#ui"+key[0].toUpperCase()+key.slice(1));if(el)data[key]=el.type==="checkbox"?el.checked:el.value.trim();});return data;
}
function syncUiPreview(){
 const d=collectUiSettings(),root=document.querySelector("#uiPreview");
 root.style.background=d.background;root.style.color="#f1eaf8";root.style.borderColor=d.primary;
 root.style.backgroundImage=d.backgroundImage? "linear-gradient(#09070d99,#09070dcc),url("+JSON.stringify(d.backgroundImage)+")":"";
 root.style.backgroundSize="cover";root.style.fontSize=(14*Number(d.textScale||1))+"px";
 root.querySelectorAll(".ui-preview-header,.ui-preview-identity,.ui-preview-wallet,.ui-preview-level,.ui-preview-gallery,.ui-preview-details,.ui-preview-privacy").forEach(el=>{el.style.background=d.cardColor;el.style.borderColor=d.primary;el.style.borderRadius=d.cardRadius+"px";});
 document.querySelector("#uiPreviewTitle").textContent=d.pageTitle||"صفحه نمونه";
 document.querySelector("#uiPreviewTitle").style.color=d.accent;
 ["Header","Identity","Wallet","Level","Gallery","Shortcuts","Details","Privacy"].forEach(k=>{const el=document.querySelector("#uiPreview"+k);const key="show"+k; if(el)el.hidden=!d[key];});
 const table=document.querySelector("#uiTablePreview"),phoneTable=document.querySelector("#uiPreviewTable");
 [table,phoneTable].forEach(root=>{if(!root)return;root.style.background=d.rowBackground;root.style.borderColor=d.rowBorder;root.style.borderRadius=d.rowRadius+"px";root.style.gap=d.rowSpacing+"px";root.querySelectorAll(".ui-table-preview-row").forEach(row=>{row.style.background=d.rowBackground;row.style.borderColor=d.rowBorder;row.style.borderRadius=d.rowRadius+"px";row.style.padding=d.rowPadding+"px";row.style.borderBottom=d.rowDivider?"1px solid "+d.rowBorder:"0";row.querySelector("small").style.display=d.rowLabels?"block":"none";row.querySelector("small").style.color=d.rowLabelColor;row.querySelector("b").style.color=d.rowValueColor;});const heading=root.querySelector(".ui-table-preview-heading");if(heading){heading.hidden=!d.tableHeader;heading.style.color=d.accent;}root.classList.toggle("table-mode",d.tableStyle==="table");root.classList.toggle("list-mode",d.tableStyle==="list");});
 const buttons=document.querySelectorAll("#uiPreviewShortcuts button");
 [d.editLabel,d.galleryLabel,d.privacyLabel].forEach((v,i)=>{if(buttons[i])buttons[i].textContent=v;});
 buttons.forEach(b=>{b.style.borderRadius=d.cardRadius+"px";b.style.background=d.buttonStyle==="outline"?"transparent":d.buttonStyle==="solid"?d.primary:d.buttonStyle==="glass"?"#ffffff18":"linear-gradient(110deg,"+d.primary+","+d.accent+")";b.style.border=d.buttonStyle==="outline"?"1px solid "+d.primary:"1px solid transparent";});
 document.querySelector("#uiPreviewWallet").style.color=d.accent;
 document.querySelector("#uiPreviewLevel").style.color=d.accent;
}
document.querySelectorAll("#uiStudioForm input,#uiStudioForm select").forEach(el=>{el.addEventListener("input",syncUiPreview);el.addEventListener("change",syncUiPreview);});
document.querySelector("#uiTargetPage").addEventListener("change",()=>{
 const current=collectUiSettings();current.targetPage=activeUiPage;pageUiSettings[activeUiPage]=current;
 activeUiPage=document.querySelector("#uiTargetPage").value;
 const next=pageUiSettings[activeUiPage]||{};
 applyUiFormValues(next);
});

document.querySelector("#uiResetPreview").addEventListener("click",()=>{document.querySelector("#uiStudioForm").reset();syncUiPreview();});
document.querySelector("#uiStudioForm").addEventListener("submit",async event=>{
 event.preventDefault();const status=document.querySelector("#uiStudioStatus"),data=collectUiSettings();
 for(const key of ["primary","accent","background","cardColor","rowBackground","rowBorder","rowLabelColor","rowValueColor"])if(!/^#[0-9a-fA-F]{6}$/.test(data[key])){status.textContent="کد رنگ "+key+" معتبر نیست.";return;}
 if(data.backgroundImage&&!/^https:\/\//i.test(data.backgroundImage)){status.textContent="آدرس پس‌زمینه باید با https شروع شود.";return;}
 status.textContent="در حال ذخیره تنظیمات رابط کاربری...";
 try{pageUiSettings[data.targetPage]=data;await setDoc(settingsRef,{pageUi:pageUiSettings,profileUi:data,updatedAt:serverTimestamp()},{merge:true});status.textContent="طراحی صفحه با موفقیت ذخیره شد.";}
 catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}
});
syncUiPreview();

/* Smart all-pages visual designer: draft locally, publish explicitly to Firestore. */
const designerPageNames={home:"خانه",game:"بازی",chat:"پیام‌رسان",shop:"فروشگاه",profile:"پروفایل"};
const designerDefaults={
 home:[["header","Mafia Online","♠","#843BE8","100"],["profileHeader","آواتار پروفایل در سربرگ","👤","#E7B85B","100"],["profile","کارت پروفایل من در صفحه خانه","👤","#C18A2B","100"],["room","ورود به اتاق بازی","♟","#843BE8","100"],["rules","قوانین و مقررات","📜","#E7B85B","100"]],
 game:[["random","بازی تصادفی","🎲","#843BE8","100"],["friends","بازی دوستانه","♟","#168C86","100"],["history","تاریخچه بازی","◷","#3976D3","100"]],
 chat:[["inbox","گفتگوها","✉","#843BE8","100"],["friends","دوستان","♙","#168C86","100"],["notice","اعلان‌ها","♢","#E7B85B","100"]],
 shop:[["coins","خرید سکه","🪙","#C18A2B","100"],["vip","اشتراک VIP","👑","#843BE8","100"],["items","محصولات","▣","#3976D3","100"]],
 profile:[["identity","اطلاعات بازیکن","👤","#843BE8","100"],["gallery","گالری شخصی","▦","#168C86","100"],["privacy","تنظیمات و حریم خصوصی","⚙","#E7B85B","100"]]
};
let designerData={},designerSelected=-1;
const designerDraftKey="mafiaOnlineVisualDesignerDraftV1";
const designerEls=id=>document.getElementById("designer"+id);
function designerCurrent(){return designerData[designerEls("Page").value]||[];}
function designerSaveCurrent(){designerData[designerEls("Page").value]=designerCurrent();}
function designerRender(){
 const list=designerCurrent(),host=designerEls("Sections"),canvas=designerEls("PreviewCanvas");
 designerEls("Count").textContent=list.length+" بخش";
 host.innerHTML="";canvas.innerHTML="";
 list.forEach((item,index)=>{
  const row=document.createElement("div");row.className="designer-section-row"+(index===designerSelected?" selected":"");
  const name=document.createElement("button");name.type="button";name.className="designer-select-item";name.textContent=(item.icon||"") +" "+(item.title||"بخش بدون عنوان");name.addEventListener("click",()=>{designerSelected=index;designerRender();designerLoadSelected();});
  const actions=document.createElement("div");actions.className="designer-row-actions";
  [["↑",-1],["↓",1]].forEach(([label,delta])=>{const b=document.createElement("button");b.type="button";b.textContent=label;b.disabled=index+delta<0||index+delta>=list.length;b.addEventListener("click",()=>{[list[index],list[index+delta]]=[list[index+delta],list[index]];designerSelected=index+delta;designerSaveCurrent();designerRender();designerLoadSelected();});actions.append(b);});
  row.append(name,actions);host.append(row);
  if(item.visible!==false){const card=document.createElement("div");card.className="designer-preview-item kind-"+(item.type||"card");card.style.borderColor=item.color||"#843BE8";card.style.background=(item.color||"#843BE8")+"22";card.style.transform="scale("+(Number(item.size||100)/100)+")";card.style.transformOrigin="top center";card.innerHTML="";const icon=document.createElement("span");icon.textContent=item.icon||"";const title=document.createElement("b");title.textContent=item.title||"";card.append(icon,title);canvas.append(card);}
 });
 designerEls("PreviewPage").textContent=designerPageNames[designerEls("Page").value];
}
function designerLoadSelected(){
 const item=designerCurrent()[designerSelected],empty=!item;
 ["Title","Icon","Color","Size","Visible","DeleteBtn"].forEach(k=>designerEls(k).disabled=empty);
 designerEls("SelectedName").textContent=item?("نوع: "+(item.type||"card")):"ابتدا یک بخش را انتخاب کن";
 if(!item)return;
 designerEls("Title").value=item.title||"";designerEls("Icon").value=item.icon||"";designerEls("Color").value=item.color||"#843BE8";designerEls("Size").value=item.size||100;designerEls("SizeValue").textContent=(item.size||100)+"٪";designerEls("Visible").checked=item.visible!==false;designerEls("PositionField").hidden=item.id!=="profile";designerEls("Position").value=item.position||"top";
}
function designerUpdateSelected(){
 const item=designerCurrent()[designerSelected];if(!item)return;
 item.title=designerEls("Title").value;item.icon=designerEls("Icon").value;item.color=designerEls("Color").value;item.size=Number(designerEls("Size").value);item.visible=designerEls("Visible").checked;
 if(item.id==="profile")item.position=designerEls("Position").value;
 designerEls("SizeValue").textContent=item.size+"٪";designerSaveCurrent();designerRender();designerLoadSelected();
}
function designerLoadPublished(data={}){
 const pages=data.pageUi||{};
 designerData={};
 Object.keys(designerPageNames).forEach(key=>{
  const saved=pages[key]?.designerSections;
  designerData[key]=Array.isArray(saved)?saved.map(x=>({...x})):designerDefaults[key].map(([id,title,icon,color,size])=>({id,type:"card",title,icon,color,size:Number(size),visible:true,...((id==="profile"||id==="profileHeader")?{position:"top"}:{})}));
  if(key==="home"){
   if(!designerData[key].some(x=>x.id==="profileHeader"))designerData[key].splice(1,0,{id:"profileHeader",type:"card",title:"آواتار پروفایل در سربرگ",icon:"👤",color:"#E7B85B",size:100,visible:true});
   if(!designerData[key].some(x=>x.id==="profile"))designerData[key].splice(2,0,{id:"profile",type:"card",title:"کارت پروفایل من در صفحه خانه",icon:"👤",color:"#C18A2B",size:100,visible:false,position:"top"});
   const header=designerData[key].find(x=>x.id==="profileHeader");header.visible=data.homeLayout?.showHeaderProfile??true;
   const profile=designerData[key].find(x=>x.id==="profile");profile.visible=data.homeLayout?.showProfile??false;profile.position=data.homeLayout?.profilePosition||profile.position||"top";
  }
 });
 designerSelected=designerCurrent().length?0:-1;designerRender();designerLoadSelected();
}
designerEls("Page").addEventListener("change",()=>{designerSelected=designerCurrent().length?0:-1;designerRender();designerLoadSelected();});
["Title","Icon","Color","Size","Visible"].forEach(k=>designerEls(k).addEventListener("input",designerUpdateSelected));
designerEls("Position").addEventListener("change",designerUpdateSelected);
designerEls("AddBtn").addEventListener("click",()=>{const type=designerEls("AddType").value;const list=designerCurrent();list.push({id:"custom-"+Date.now(),type,title:({card:"کارت جدید",button:"دکمه جدید",banner:"بنر جدید",text:"متن جدید",divider:"جداکننده"})[type],icon:type==="button"?"✦":"◇",color:"#843BE8",size:100,visible:true});designerSelected=list.length-1;designerSaveCurrent();designerRender();designerLoadSelected();});
designerEls("DeleteBtn").addEventListener("click",()=>{if(designerSelected<0)return;designerCurrent().splice(designerSelected,1);designerSelected=Math.min(designerSelected,designerCurrent().length-1);designerSaveCurrent();designerRender();designerLoadSelected();});
designerEls("DraftBtn").addEventListener("click",()=>{try{localStorage.setItem(designerDraftKey,JSON.stringify(designerData));designerEls("Status").textContent="پیش‌نویس این دستگاه ذخیره شد؛ هنوز منتشر نشده است.";}catch(e){designerEls("Status").textContent="ذخیره پیش‌نویس ناموفق بود: "+e.message;}});
designerEls("ReloadBtn").addEventListener("click",async()=>{designerEls("Status").textContent="در حال بارگذاری نسخه منتشرشده...";try{const snap=await getDoc(settingsRef);designerLoadPublished(snap.exists()?snap.data():{});designerEls("Status").textContent="نسخه منتشرشده بارگذاری شد.";}catch(e){designerEls("Status").textContent="خطا: "+e.message;}});
designerEls("PublishBtn").addEventListener("click",async()=>{
 if(!confirm("تنظیمات طراحی پنج صفحه در Firebase منتشر شود؟"))return;
 designerEls("Status").textContent="در حال انتشار تنظیمات...";
 try{
  const snapshot=await getDoc(settingsRef),current=snapshot.exists()?snapshot.data():{},pageUi={...(current.pageUi||{})};
  Object.keys(designerPageNames).forEach(key=>{pageUi[key]={...(pageUi[key]||{}),designerSections:designerData[key]||[]};});
  const homeItems=designerData.home||[];const profileItem=homeItems.find(x=>x.id==="profile");const headerProfileItem=homeItems.find(x=>x.id==="profileHeader");const roomItem=homeItems.find(x=>x.id==="room");const rulesItem=homeItems.find(x=>x.id==="rules");
  const homeLayout={...(current.homeLayout||{}),showHeaderProfile:headerProfileItem?headerProfileItem.visible!==false:(current.homeLayout?.showHeaderProfile??true),showProfile:!!profileItem&&profileItem.visible!==false,profilePosition:profileItem?.position||current.homeLayout?.profilePosition||"top",showRoomEntry:roomItem?roomItem.visible!==false:(current.homeLayout?.showRoomEntry??true),showRulesTile:rulesItem?rulesItem.visible!==false:(current.homeLayout?.showRulesTile??true)};
  await setDoc(settingsRef,{pageUi,homeLayout,designerPublishedAt:serverTimestamp(),updatedAt:serverTimestamp()},{merge:true});
  designerEls("Status").textContent="انتشار انجام شد: نمایش/حذف و جایگاه پروفایل، قوانین و ورود به اتاق‌ها در صفحه خانه به تنظیمات واقعی اپ متصل است. سایر صفحات هنوز نیازمند اتصال رندرر اندروید هستند.";
 }catch(e){designerEls("Status").textContent="انتشار ناموفق بود: "+e.message;}
});
try{const draft=JSON.parse(localStorage.getItem(designerDraftKey)||"null");if(draft&&Object.keys(draft).length){designerData=draft;Object.keys(designerPageNames).forEach(key=>{if(!Array.isArray(designerData[key]))designerData[key]=designerDefaults[key].map(([id,title,icon,color,size])=>({id,type:"card",title,icon,color,size:Number(size),visible:true}));});designerSelected=designerCurrent().length?0:-1;designerRender();designerLoadSelected();}else designerLoadPublished({});}catch(_){designerLoadPublished({});}

if(missingConfig){showLogin("ابتدا فایل admin/firebase-config.js را با تنظیمات Web app در Firebase تکمیل کنید.");loginForm.querySelector("button").disabled=true;}
else{
 const app=initializeApp(firebaseConfig);auth=getAuth(app);const db=getFirestore(app);settingsRef=doc(db,"publicSettings","app");
 onAuthStateChanged(auth,async user=>{
  if(!user){showLogin();return;}
  if(user.uid!==ADMIN_UID){await signOut(auth);showLogin("این حساب اجازه ورود به پنل مدیریت را ندارد.");return;}
  currentUser=user;
  showAdmin(user);
  try{await loadSettings();}catch(error){saveStatus.textContent="خطا در خواندن تنظیمات: "+error.message;}
 });
 loginForm.addEventListener("submit",async event=>{
  event.preventDefault();loginError.textContent="";
  const email=document.querySelector("#email").value.trim();const password=document.querySelector("#password").value;
  try{const credential=await signInWithEmailAndPassword(auth,email,password);if(credential.user.uid!==ADMIN_UID){await signOut(auth);showLogin("این حساب مدیر اصلی نیست.");}}
  catch(error){loginError.textContent="ورود ناموفق بود: "+(error.code||error.message||"خطای ناشناخته");}
 });
 document.querySelector("#logoutBtn").addEventListener("click",()=>signOut(auth));
 const aiImageForm=document.querySelector("#aiImageForm");
 aiImageForm.addEventListener("submit",async event=>{
  event.preventDefault();
  const prompt=document.querySelector("#aiImagePrompt").value.trim();
  const button=document.querySelector("#aiGenerateBtn");
  const status=document.querySelector("#aiImageStatus");
  const resultBox=document.querySelector("#aiImageResult");
  const image=document.querySelector("#aiGeneratedImage");
  if(prompt.length<5||prompt.length>1000){status.textContent="توضیح تصویر باید بین ۵ تا ۱۰۰۰ نویسه باشد.";return;}
  if(!currentUser){status.textContent="ابتدا دوباره وارد حساب مدیر شوید.";return;}
  button.disabled=true;status.textContent="در حال ساخت تصویر؛ لطفاً صفحه را نبندید...";
  resultBox.hidden=true;
  try{
   const token=await currentUser.getIdToken();
   const response=await fetch("https://mafia-online-ai.erfanforozanfar.workers.dev/generate-image",{
    method:"POST",
    headers:{"Authorization":"Bearer "+token,"Content-Type":"application/json"},
    body:JSON.stringify({prompt})
   });
   const data=await response.json();
   if(!response.ok)throw new Error(data.error||"ساخت تصویر ناموفق بود.");
   if(!data.imageBase64)throw new Error("تصویری از سرویس دریافت نشد.");
   image.src="data:"+(data.mimeType||"image/png")+";base64,"+data.imageBase64;
   resultBox.hidden=false;status.textContent="تصویر ساخته شد؛ این فقط پیش‌نمایش است.";
  }catch(error){status.textContent="خطا: "+(error.message||"ارتباط با سرویس برقرار نشد.");}
  finally{button.disabled=false;}
 });

 document.querySelector("#saveAppStatusBtn").addEventListener("click",async()=>{
  const status=document.querySelector("#appStatusSave");status.textContent="در حال ذخیره...";
  try{await setDoc(settingsRef,{appEnabled:document.querySelector("#appEnabled").checked,updatedAt:serverTimestamp()},{merge:true});status.textContent="وضعیت برنامه ذخیره شد.";}catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}
 });
 document.querySelector("#saveReferralRewardsBtn").addEventListener("click",async()=>{
  const status=document.querySelector("#referralRewardsStatus");
  const inviter=Number(document.querySelector("#referralInviterRewardCoins").value),newUser=Number(document.querySelector("#referralNewUserRewardCoins").value);
  if(!Number.isSafeInteger(inviter)||inviter<1||inviter>10000||!Number.isSafeInteger(newUser)||newUser<1||newUser>10000){status.textContent="هر دو پاداش باید عدد صحیح بین ۱ تا ۱۰٬۰۰۰ باشند.";return;}
  status.textContent="در حال ذخیره...";
  try{await setDoc(settingsRef,{referralInviterRewardCoins:inviter,referralNewUserRewardCoins:newUser,updatedAt:serverTimestamp()},{merge:true});status.textContent="پاداش‌های دعوت ذخیره شدند.";}
  catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}
 });
 document.querySelector("#saveRoomControlsBtn").addEventListener("click",async()=>{
  const status=document.querySelector("#roomControlsSave");status.textContent="در حال ذخیره...";
  try{await setDoc(settingsRef,{roomsEnabled:document.querySelector("#roomsEnabled").checked,allowRoomCreation:document.querySelector("#allowRoomCreation").checked,allowRoomJoining:document.querySelector("#allowRoomJoining").checked,updatedAt:serverTimestamp()},{merge:true});status.textContent="تنظیمات اتاق‌ها ذخیره شد.";}catch(error){status.textContent="ذخیره ناموفق بود: "+error.message;}
 });
 settingsForm.addEventListener("submit",async event=>{
  event.preventDefault();saveStatus.textContent="در حال ذخیره...";
  const color=document.querySelector("#primaryColor").value.trim();
  if(color&&!/^#[0-9a-fA-F]{6}$/.test(color)){saveStatus.textContent="رنگ باید به شکل #843BE8 باشد.";return;}
  for(const id of ["bannerUrl","randomGameBannerUrl","friendlyGameBannerUrl","gameHistoryBannerUrl","watchGameBannerUrl"]){
   const value=document.querySelector("#"+id).value.trim();
   if(value&&!/^https:\/\//i.test(value)){saveStatus.textContent="آدرس بنرها باید با https شروع شود.";return;}
  }
  try{
   await setDoc(settingsRef,{
    appName:document.querySelector("#appName").value.trim(),primaryColor:color||"#843BE8",
    bannerUrl:document.querySelector("#bannerUrl").value.trim(),
    randomGameBannerUrl:document.querySelector("#randomGameBannerUrl").value.trim(),
    friendlyGameBannerUrl:document.querySelector("#friendlyGameBannerUrl").value.trim(),
    gameHistoryBannerUrl:document.querySelector("#gameHistoryBannerUrl").value.trim(),
    watchGameBannerUrl:document.querySelector("#watchGameBannerUrl").value.trim(),
    announcement:document.querySelector("#announcement").value.trim(),
    showShop:document.querySelector("#showShop").checked,showChat:document.querySelector("#showChat").checked,
    navHomeLabel:document.querySelector("#navHomeLabel").value.trim()||"خانه",navHomeIcon:document.querySelector("#navHomeIcon").value.trim()||"⌂",
    navGameLabel:document.querySelector("#navGameLabel").value.trim()||"بازی",navGameIcon:document.querySelector("#navGameIcon").value.trim()||"♟",
    navChatLabel:document.querySelector("#navChatLabel").value.trim()||"چت",navChatIcon:document.querySelector("#navChatIcon").value.trim()||"◉",
    navShopLabel:document.querySelector("#navShopLabel").value.trim()||"فروشگاه",navShopIcon:document.querySelector("#navShopIcon").value.trim()||"◇",
    navOrder:navOrder.join(","),updatedAt:serverTimestamp()
   },{merge:true});
   saveStatus.textContent="تنظیمات با موفقیت ذخیره شد.";
  }catch(error){saveStatus.textContent="ذخیره انجام نشد؛ اتصال و قوانین Firestore را بررسی کنید.";}
 });
}