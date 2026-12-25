(function(){
  var todos=Array.prototype.slice.call(document.querySelectorAll('article'));
  var buscar=document.getElementById('buscar'), clase=document.getElementById('clase'),
      nivel=document.getElementById('nivel'), orden=document.getElementById('orden'),
      lista=document.getElementById('lista'), total=document.getElementById('total');
  function normal(t){return t.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();}
  // [clase, nivel] de un conjuro que cumplen los filtros elegidos
  function pares(a){
    return (a.dataset.niv||'').split(' ').filter(Boolean).map(function(p){return p.split(':');})
      .filter(function(p){return (!clase.value||p[0]===clase.value)&&(!nivel.value||p[1]===nivel.value);});
  }
  var nombreClase={};
  if(clase) Array.prototype.forEach.call(clase.options,function(o){nombreClase[o.value]=o.text;});
  function clave(a){
    var p=pares(a);
    if(orden.value==='nivel') return p.length?Math.min.apply(null,p.map(function(x){return +x[1];})):99;
    var k=p.map(function(x){return normal(nombreClase[x[0]]||'')+' '+x[1];}).sort();
    return k.length?k[0]:'~';
  }
  function aplicar(){
    var q=normal(buscar.value), n=0;
    todos.forEach(function(a){
      var filtra=clase&&(clase.value||nivel.value);
      a.hidden=a.dataset.n.indexOf(q)<0||!!(filtra&&!pares(a).length);
      if(!a.hidden) n++;
    });
    if(lista){
      var por=orden.value;
      todos.slice().sort(function(a,b){
        if(por!=='nombre'){var x=clave(a),y=clave(b); if(x<y) return -1; if(x>y) return 1;}
        return a.dataset.n.localeCompare(b.dataset.n);
      }).forEach(function(a){lista.appendChild(a);});
      total.textContent=n+' conjuros';
    }
    document.querySelectorAll('section').forEach(function(s){s.hidden=!s.querySelector('article:not([hidden])');});
  }
  buscar.addEventListener('input',aplicar);
  if(clase){
    clase.addEventListener('change',function(){if(clase.value) orden.value='nivel'; aplicar();});
    nivel.addEventListener('change',aplicar); orden.addEventListener('change',aplicar);
    aplicar();
  }
})();
