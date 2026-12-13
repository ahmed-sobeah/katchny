import guides from "./guides.js";
const $ = (q) => document.querySelector(q),
  main = $("main"),
  modal = $("dialog");
const esc = (v) =>
  String(v ?? "").replace(/[&<>"']/g, (c) => "&#" + c.charCodeAt(0) + ";");
let api,
  user,
  data = {},
  timer;
function notice(text) {
  $("#notice").textContent = text;
  $("#notice").hidden = false;
  clearTimeout(timer);
  timer = setTimeout(() => ($("#notice").hidden = true), 6000);
}
function fail(e) {
  notice(
    e.code === "auth/invalid-credential"
      ? "Check your email and password."
      : "Request failed. " + (e.code || "Check your connection and retry."),
  );
}
const verified = () => user?.emailVerified;
const login = '<a class="btn" href="#login">Log in</a>';
const sports = () =>
  data.sports?.length
    ? data.sports.map((s) => ({
        ...guides.find((g) => g.name.toLowerCase() === s.name.toLowerCase()),
        ...s,
      }))
    : guides;
const image = (s, coach = false) => {
  const url = coach ? s.photo_url : s.image_url;
  const key = guides.find((g) =>
    String(coach ? s.specialty : s.name)
      .toLowerCase()
      .includes(g.id),
  )?.id;
  return /^https:\/\//i.test(url)
    ? esc(url)
    : key
      ? "images/" + (coach ? "coach" : "sport") + "-" + key + ".png"
      : "images/logo.png";
};
const card = (s) =>
  `<a class="sport" href="#sport/${encodeURIComponent(s.id)}"><img src="${image(s)}" alt=""><small>${esc(s.level || s.category)}</small><b>${esc(s.name)} <span>↗</span></b></a>`;
const coachCard = (c) =>
  `<article><img src="${image(c, true)}" alt=""><section><b>${esc(c.name)}</b><p>${esc(c.specialty)} · ${esc(c.location)}</p><button data-coach="${esc(c.id)}">View coach ↗</button></section></article>`;
const heading = (title, route) =>
  `<h2>${title}<a href="#${route}">View all →</a></h2>`;
const future = (list) =>
  (list || [])
    .filter((s) => s.starts_at?.toMillis() > Date.now())
    .sort((a, b) => a.starts_at.toMillis() - b.starts_at.toMillis());
const date = (s) =>
  s.starts_at
    .toDate()
    .toLocaleString("en-GB", { dateStyle: "medium", timeStyle: "short" });
function home() {
  const next = future(data.sessions)[0];
  return `<div class="hero"><div><em>YOUR FITNESS JOURNEY</em><h1>Find your sport.<br><i>Build your strength.</i></h1><p>Explore sports, meet coaches and plan your next session.</p><a class="btn" href="#sports">Explore sports ↗</a> <a class="outline" href="#coaches">Find a coach</a></div><img alt="Boxing training" src="images/sport-boxing.png"></div>
<h2>Your next session</h2><section>${next ? esc(next.coach_name) + " · " + date(next) : verified() ? 'No upcoming sessions. <a href="#coaches">Find a coach →</a>' : login + " to see your sessions."}</section>
${heading("Explore popular sports", "sports")}<div class="grid">${sports().slice(0, 8).map(card).join("")}</div>
${heading("Explore coaches", "coaches")}${verified() ? '<div class="grid">' + (data.coaches?.slice(0, 8).map(coachCard).join("") || "No coaches available.") + "</div>" : login + " to browse verified coaches."}
<h2>A smarter way to get moving</h2><div class="steps"><section>01　Choose your sport</section><section>02　Find a coach</section><section>03　Book a session</section></div>`;
}
function directory(coach) {
  const list = coach ? data.coaches || [] : sports();
  const field = coach ? "specialty" : "category";
  const options = (key) =>
    [...new Set(list.map((s) => s[key]).filter(Boolean))]
      .map((v) => `<option>${esc(v)}</option>`)
      .join("");
  main.innerHTML = `<h1>${coach ? "Find your perfect coach" : "Sports Dictionary"}</h1><p>${coach ? "Connect with a coach for your next session." : "Everything you need to know about each sport."}</p><form id="filters"><input type="search" aria-label="Search" placeholder="Search ${coach ? "coaches, sports or locations" : "sports"}…"><select aria-label="Category"><option value="">All ${coach ? "sports" : "categories"}</option>${options(field)}</select>${coach ? '<select aria-label="Location"><option value="">All locations</option>' + options("location") + "</select>" : ""}<button type="reset">Reset</button></form><div class="grid"></div>`;
  const form = $("#filters");
  function filter() {
    const [search, type, place] = form.elements;
    const matches = list.filter(
      (s) =>
        (!type.value || s[field] === type.value) &&
        (!coach || !place.value || s.location === place.value) &&
        [s.name, s[field], s.location]
          .join(" ")
          .toLowerCase()
          .includes(search.value.trim().toLowerCase()),
    );
    $(".grid").innerHTML =
      coach && !verified()
        ? "<section>" + login + " to see coaches.</section>"
        : matches.map(coach ? coachCard : card).join("") ||
          "<p>No matches found. Try resetting your filters.</p>";
  }
  form.oninput = filter;
  form.onreset = () => setTimeout(filter);
  filter();
}
function detail(s) {
  return `<a href="#sports">← Sports Dictionary</a><div class="banner"><img src="${image(s)}" alt=""><h1>${esc(s.name)}</h1></div><section>${esc([s.category, s.level, s.intensity].filter(Boolean).join(" · "))}</section><h2>About the sport</h2><p>${esc(s.description)}</p>${Object.entries(
    {
      steps: "Getting started",
      rules: "Rules",
      gear: "Equipment",
      benefits: "Benefits",
    },
  )
    .map(([key, label]) =>
      s[key]?.length
        ? "<h2>" +
          label +
          "</h2>" +
          s[key].map((x) => "<section>" + esc(x) + "</section>").join("")
        : "",
    )
    .join("")}<h2>Related sports</h2><div class="grid">${sports()
    .filter((x) => x !== s)
    .slice(0, 4)
    .map(card)
    .join(
      "",
    )}</div><h2>Ready to start?</h2><a class="btn" href="#coaches">Find a coach ↗</a>`;
}
function authPage(mode) {
  const title = {
    login: "Welcome Back",
    signup: "Create account",
    reset: "Forgot password",
    verify: "Verify your account",
  }[mode];
  main.innerHTML = `<div class="auth"><img src="images/logo.png" alt="Katchny"><form><em>Welcome to Katchny</em><h1>${title}</h1>${mode === "verify" ? "<p>Open the verification link in your email, then reload this page.</p>" : 'Email<input name="email" required type="email" autocomplete="email">' + (mode === "reset" ? "" : 'Password<input name="password" type="password" required minlength="6" autocomplete="' + (mode === "login" ? "current" : "new") + '-password">')}<button>${{ login: "Log in", reset: "Send reset link", signup: "Create account", verify: "Resend link" }[mode]}</button>${mode === "login" ? '<a href="#reset">Forgot password?</a><button class="outline" type="button" id="google">Continue with Google</button><a href="#signup">Create account</a>' : mode === "verify" ? '<a href="">Reload</a>' : '<a href="#login">Back to login</a>'}</form></div>`;
  const form = $(".auth form");
  async function submit(action) {
    if (!api)
      return notice(
        "Firebase is unavailable. Check your connection and reload.",
      );
    const button = form.querySelector("button");
    button.disabled = true;
    try {
      await api.account(action, form.email?.value.trim(), form.password?.value);
      if (action === "reset") {
        notice("If registered, check your inbox for a reset link.");
        location.hash = "login";
      }
      if (["signup", "verify"].includes(action))
        notice("Verification email sent.");
    } catch (e) {
      fail(e);
    } finally {
      button.disabled = false;
    }
  }
  form.onsubmit = (e) => {
    e.preventDefault();
    submit(mode);
  };
  if ($("#google")) $("#google").onclick = () => submit("google");
}
function render() {
  const [route, id] = location.hash.slice(1).split("/");
  $("#account").innerHTML = user
    ? '<button id="logout">Log out</button>'
    : login;
  if (user) $("#logout").onclick = () => api.account("logout").catch(fail);
  document
    .querySelectorAll("header a")
    .forEach((a) =>
      a.classList.toggle("active", a.hash === "#" + (route || "home")),
    );
  if (user && !verified()) return authPage("verify");
  if (!user && ["login", "signup", "reset"].includes(route))
    return authPage(route);
  if (route === "sports" || route === "coaches")
    return directory(route === "coaches");
  const sport = sports().find((s) => encodeURIComponent(s.id) === id);
  main.innerHTML = route === "sport" && sport ? detail(sport) : home();
}
window.onhashchange = () => {
  modal.close();
  render();
  scrollTo(0, 0);
};
document.onclick = async (e) => {
  const { coach, slot } = e.target.dataset;
  if (coach) {
    const c = data.coaches.find((c) => c.id === coach);
    modal.innerHTML = `<button class="close">×</button><h2>${esc(c.name)}</h2><p>${esc(c.bio)}</p><h3>Available sessions</h3>${
      future(data.open)
        .filter((s) => s.coach_id === coach)
        .map(
          (s) => `<button data-slot="${esc(s.id)}">Book · ${date(s)}</button>`,
        )
        .join("") || "No upcoming slots."
    }`;
    $(".close").onclick = () => modal.close();
    modal.showModal();
  }
  if (slot && confirm("Book this session?")) {
    modal.close();
    try {
      await api.book(slot);
      notice("Session booked.");
      location.hash = "home";
    } catch (e) {
      fail(e);
    }
  }
};
$("#bot").onclick = () => {
  if (!verified()) {
    location.hash = "login";
    return;
  }
  $("aside").hidden = false;
  $("#chat input").focus();
};
$("#close").onclick = () => ($("aside").hidden = true);
$("#chat").onsubmit = async (e) => {
  e.preventDefault();
  const input = $("#chat input"),
    text = input.value.trim();
  if (text) {
    input.value = "";
    try {
      await api.send(text);
    } catch (e) {
      fail(e);
    }
  }
};
render();
import("./firebase.js")
  .then((module) => {
    api = module;
    api.watch(
      (u) => {
        if (!u && !user) return;
        user = u;
        data = {};
        modal.close();
        $("aside").hidden = true;
        $("#messages").replaceChildren();
        if (
          verified() &&
          ["#login", "#signup", "#verify"].includes(location.hash)
        )
          location.hash = "home";
        else if (user && !verified()) location.hash = "verify";
        render();
      },
      (key, items) => {
        data[key] = items;
        if (key === "messages") {
          const box = $("#messages");
          box.innerHTML = items
            .map(
              (m) =>
                '<section class="' +
                (m.role === "user" ? "mine" : "") +
                '">' +
                esc(m.text) +
                "</section>",
            )
            .join("");
          box.scrollTop = box.scrollHeight;
        } else if (
          key !== "open" &&
          (!location.hash ||
            location.hash === "#home" ||
            (location.hash.startsWith("#sport") && key === "sports") ||
            (location.hash === "#coaches" && key === "coaches"))
        )
          render();
      },
      fail,
    );
  })
  .catch(() => notice("Firebase unavailable. Showing local sport guides."));

const themeButton = document.querySelector("#theme");
const root = document.documentElement;
function updateThemeLabel() {
  const label =
    root.dataset.theme === "light"
      ? "Switch to dark mode"
      : "Switch to light mode";
  themeButton.title = label;
  themeButton.setAttribute("aria-label", label);
}
updateThemeLabel();
themeButton.addEventListener("click", () => {
  const theme = root.dataset.theme === "light" ? "dark" : "light";
  root.dataset.theme = theme;
  updateThemeLabel();
  try {
    localStorage.setItem("katchny.theme", theme);
  } catch {
    // Keep the selected theme for this page even without storage.
  }
});
