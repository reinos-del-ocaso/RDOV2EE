document.getElementById('buscar').addEventListener('input',function(){
  var q=this.value.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
  document.querySelectorAll('article').forEach(function(a){a.hidden=a.dataset.n.indexOf(q)<0;});
  document.querySelectorAll('section').forEach(function(s){s.hidden=!s.querySelector('article:not([hidden])');});
});
