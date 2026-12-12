// Reads site-info.json (written by the deploy build) and fills the page.
// Opened from disk or before a deploy, the file is missing and the label stays UNSET.
var ENVIRONMENT = "UNSET";
document.getElementById("env-label").textContent = ENVIRONMENT;

fetch("site-info.json")
  .then(function (r) { return r.ok ? r.json() : null; })
  .then(function (info) {
    if (!info) { return; }
    document.getElementById("env-label").textContent = info.environment;
    var list = document.getElementById("participants");
    info.participants.forEach(function (name) {
      var li = document.createElement("li");
      var a = document.createElement("a");
      a.href = "participants/" + encodeURIComponent(name) + "/index.html";
      a.textContent = name;
      li.appendChild(a);
      list.appendChild(li);
    });
  })
  .catch(function () { /* page still works without the list */ });
