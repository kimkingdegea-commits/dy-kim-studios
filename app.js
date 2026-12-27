const year=document.getElementById('year');
if(year) year.textContent=new Date().getFullYear();

const menu=document.querySelector('.menu-toggle');
const header=document.querySelector('.topbar');
if(menu&&header){
  menu.setAttribute('aria-expanded','false');
  menu.addEventListener('click',()=>{
    const open=header.classList.toggle('nav-open');
    menu.setAttribute('aria-expanded',String(open));
    menu.setAttribute('aria-label',open?'Close menu':'Open menu');
    menu.textContent=open?'×':'☰';
  });
}
document.querySelectorAll('.topbar nav a').forEach(link=>link.addEventListener('click',()=>{
  header?.classList.remove('nav-open');
  menu?.setAttribute('aria-expanded','false');
  if(menu){menu.setAttribute('aria-label','Open menu');menu.textContent='☰';}
}));

let activeFilter='all';
const search=document.getElementById('resource-search');
const cards=[...document.querySelectorAll('.resource-card')];
function filterResources(){
  const query=(search?.value||'').trim().toLocaleLowerCase();
  cards.forEach(card=>{
    const matchesType=activeFilter==='all'||card.dataset.type===activeFilter;
    const matchesText=card.textContent.toLocaleLowerCase().includes(query);
    card.hidden=!(matchesType&&matchesText);
  });
}
document.querySelectorAll('.filter').forEach(button=>button.addEventListener('click',()=>{
  document.querySelectorAll('.filter').forEach(item=>{
    item.classList.remove('active');
    item.setAttribute('aria-pressed','false');
  });
  button.classList.add('active');
  button.setAttribute('aria-pressed','true');
  activeFilter=button.dataset.filter||'all';
  filterResources();
}));
if(search) search.addEventListener('input',filterResources);
