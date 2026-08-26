// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/nac_app"
import topbar from "../vendor/topbar"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const CONFIRM_RESOLVED_ATTRIBUTE = "data-confirm-resolved"
const SESSION_TIMEOUT_MS = 5 * 60 * 1000
const KEEP_ALIVE_INTERVAL_MS = 30 * 1000

const authenticatedSessionActive = () => {
  return Boolean(document.querySelector("#layout-logout-link, #dashboard-logout-link"))
}

const loginPageActive = () => {
  return Boolean(document.querySelector("#login-form"))
}

const rememberedSessionActive = () => {
  return document.cookie
    .split(";")
    .some(cookie => cookie.trim().startsWith("_nac_app_remembered=true"))
}

let sessionTimeoutTimer
let lastKeepAliveAt = Date.now()

const keepSessionAlive = () => {
  if (!authenticatedSessionActive()) return
  if (Date.now() - lastKeepAliveAt < KEEP_ALIVE_INTERVAL_MS) return

  lastKeepAliveAt = Date.now()

  window.fetch("/users/session/keep_alive", {
    method: "POST",
    headers: {"x-csrf-token": csrfToken},
    credentials: "same-origin",
  }).catch(() => {})
}

const scheduleSessionTimeout = () => {
  window.clearTimeout(sessionTimeoutTimer)

  if (!authenticatedSessionActive()) return
  if (rememberedSessionActive()) return

  keepSessionAlive()

  sessionTimeoutTimer = window.setTimeout(() => {
    window.location.assign("/users/log_out")
  }, SESSION_TIMEOUT_MS)
}

window.addEventListener("pageshow", event => {
  const navigationEntry = window.performance?.getEntriesByType?.("navigation")?.[0]
  const restoredFromHistory = event.persisted || navigationEntry?.type === "back_forward"

  if (restoredFromHistory && loginPageActive()) {
    window.location.replace("/users/log_out?reason=browser_back")
  }
})

;["click", "keydown", "mousemove", "scroll", "touchstart"].forEach(eventName => {
  window.addEventListener(eventName, scheduleSessionTimeout, {passive: true})
})

scheduleSessionTimeout()

const closeSweetAlert = dialog => {
  if (!dialog) return
  dialog.classList.add("nac-swal-leaving")
  window.setTimeout(() => dialog.remove(), 160)
}

const sweetAlertIcon = icon => {
  if (icon === "success") return "hero-check-circle"
  if (icon === "error") return "hero-x-circle"
  if (icon === "warning") return "hero-exclamation-triangle"
  return "hero-information-circle"
}

const fireSweetAlert = options => {
  const {
    title = "Notice",
    text = "",
    icon = "info",
    showCancelButton = false,
    confirmButtonText = "OK",
    cancelButtonText = "Cancel",
    timer = null,
    toast = false,
  } = typeof options === "string" ? {title: options} : options

  if (toast) {
    const toastEl = document.createElement("div")
    toastEl.className = `nac-swal-toast nac-swal-${icon}`
    toastEl.innerHTML = `
      <span class="${sweetAlertIcon(icon)} size-5"></span>
      <div>
        <p class="nac-swal-toast-title"></p>
        <p class="nac-swal-toast-text"></p>
      </div>
      <button type="button" class="nac-swal-toast-close" aria-label="Close">
        <span class="hero-x-mark size-4"></span>
      </button>
    `
    toastEl.querySelector(".nac-swal-toast-title").textContent = title
    toastEl.querySelector(".nac-swal-toast-text").textContent = text

    let container = document.querySelector("[data-nac-swal-toast-container]")
    if (!container) {
      container = document.createElement("div")
      container.dataset.nacSwalToastContainer = "true"
      container.className = "nac-swal-toast-container"
      document.body.appendChild(container)
    }

    const closeToast = () => {
      toastEl.classList.add("nac-swal-toast-leaving")
      window.setTimeout(() => toastEl.remove(), 180)
    }

    toastEl.querySelector(".nac-swal-toast-close").addEventListener("click", closeToast)
    container.appendChild(toastEl)
    window.setTimeout(closeToast, timer || 4200)

    return Promise.resolve({isConfirmed: true})
  }

  document.querySelectorAll("[data-nac-swal-dialog]").forEach(closeSweetAlert)

  const dialog = document.createElement("div")
  dialog.dataset.nacSwalDialog = "true"
  dialog.className = `nac-swal-overlay nac-swal-${icon}`
  dialog.innerHTML = `
    <section class="nac-swal-dialog" role="dialog" aria-modal="true" aria-labelledby="nac-swal-title">
      <div class="nac-swal-icon">
        <span class="${sweetAlertIcon(icon)} size-8"></span>
      </div>
      <div class="nac-swal-copy">
        <h2 id="nac-swal-title"></h2>
        <p></p>
      </div>
      <div class="nac-swal-actions">
        <button type="button" class="nac-swal-cancel"></button>
        <button type="button" class="nac-swal-accept"></button>
      </div>
    </section>
  `
  dialog.querySelector(".nac-swal-copy h2").textContent = title
  dialog.querySelector(".nac-swal-copy p").textContent = text
  dialog.querySelector(".nac-swal-cancel").textContent = cancelButtonText
  dialog.querySelector(".nac-swal-accept").textContent = confirmButtonText

  const cancelButton = dialog.querySelector(".nac-swal-cancel")
  cancelButton.hidden = !showCancelButton

  return new Promise(resolve => {
    const cancel = () => {
      closeSweetAlert(dialog)
      resolve({isConfirmed: false, isDismissed: true})
    }

    const confirm = () => {
      closeSweetAlert(dialog)
      resolve({isConfirmed: true, isDismissed: false})
    }

    dialog.addEventListener("click", event => {
      if (event.target === dialog) cancel()
    })
    cancelButton.addEventListener("click", cancel)
    dialog.querySelector(".nac-swal-accept").addEventListener("click", confirm)
    dialog.addEventListener("keydown", event => {
      if (event.key === "Escape") cancel()
    })

    document.body.appendChild(dialog)
    dialog.querySelector(".nac-swal-accept").focus()
  })
}

window.Swal = {fire: fireSweetAlert}

window.addEventListener("phx:sweet_alert", event => {
  window.Swal.fire(event.detail || {})
})

document.body.addEventListener("phoenix.link.click", event => {
  const target = event.target.closest("[data-confirm]")
  if (!target) return

  event.stopPropagation()

  if (target.hasAttribute(CONFIRM_RESOLVED_ATTRIBUTE)) {
    target.removeAttribute(CONFIRM_RESOLVED_ATTRIBUTE)
    return
  }

  event.preventDefault()

  window.Swal.fire({
    title: "Confirm action",
    text: target.getAttribute("data-confirm"),
    icon: target.textContent.toLowerCase().includes("delete") ? "warning" : "info",
    showCancelButton: true,
    confirmButtonText: "Continue",
    cancelButtonText: "Cancel",
  }).then(result => {
    if (result.isConfirmed) {
      target.setAttribute(CONFIRM_RESOLVED_ATTRIBUTE, "")
      target.click()
    } else {
      target.removeAttribute(CONFIRM_RESOLVED_ATTRIBUTE)
    }
  })
})

const PrintPage = {
  mounted() {
    this.el.addEventListener("click", () => window.setTimeout(() => window.print(), 120))
  },
}

const bindPrintTargetButtons = (root = document) => {
  root.querySelectorAll("[data-print-target]:not([data-print-target-bound])").forEach(button => {
    button.dataset.printTargetBound = "true"

    button.addEventListener("click", () => {
      const targetId = button.dataset.printTarget
      const target = targetId ? document.getElementById(targetId) : null
      if (!target) return

      document.body.dataset.printTarget = targetId
      window.setTimeout(() => window.print(), 80)
    })
  })
}

window.addEventListener("afterprint", () => {
  delete document.body.dataset.printTarget
})

const bindImageRotators = (root = document) => {
  root.querySelectorAll("[data-image-rotator]:not([data-image-rotator-bound])").forEach(image => {
    const sources = (image.dataset.imageRotatorSources || "")
      .split(",")
      .map(source => source.trim())
      .filter(Boolean)

    if (sources.length < 2) return

    image.dataset.imageRotatorBound = "true"

    sources.forEach(source => {
      const preload = new Image()
      preload.src = source
    })

    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const interval = Number.parseInt(image.dataset.imageRotatorInterval || "5000", 10)
    let currentIndex = Math.max(0, sources.indexOf(image.getAttribute("src")))

    window.setInterval(() => {
      currentIndex = (currentIndex + 1) % sources.length
      image.style.opacity = "0"

      window.setTimeout(() => {
        image.setAttribute("src", sources[currentIndex])
        image.style.opacity = "1"
      }, 350)
    }, Number.isFinite(interval) ? interval : 5000)
  })
}

bindImageRotators()
bindPrintTargetButtons()

const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, PrintPage},
})

const bindAutoDismissFlashes = (root = document) => {
  root.querySelectorAll("[data-auto-dismiss='true']:not([data-auto-dismiss-bound])").forEach(el => {
    el.dataset.autoDismissBound = "true"

    const alert = el.querySelector(".alert")
    const message = alert?.textContent?.replace(/\s+/g, " ")?.trim()

    if (message && el.classList.contains("hidden") && !el.dataset.swalToastShown) {
      el.dataset.swalToastShown = "true"
      window.Swal.fire({
        toast: true,
        icon: el.dataset.sweetAlertKind === "error" ? "error" : "success",
        title: el.dataset.sweetAlertTitle || (el.dataset.sweetAlertKind === "error" ? "Error" : "Success"),
        text: message,
      })
    }

    window.setTimeout(() => {
      el.classList.add("flash-fading-out")
      window.setTimeout(() => {
        if (!document.body.contains(el)) return

        el.click()
        el.remove()
      }, 200)
    }, 4000)
  })
}

bindAutoDismissFlashes()

const sidebarMenuStorageKey = "nac:sidebar-open-menu:v2"
const sidebarActiveClass = "nac-sidebar-active"
let sidebarIsNavigating = false

const readOpenSidebarMenus = () => {
  const storedMenus = window.localStorage.getItem(sidebarMenuStorageKey)
  if (!storedMenus) return new Set()

  try {
    const parsedMenus = JSON.parse(storedMenus)
    if (Array.isArray(parsedMenus)) return new Set(parsedMenus)
  } catch (_error) {
    // Older builds stored a single menu name. Keep that preference when upgrading.
  }

  return new Set([storedMenus])
}

const writeOpenSidebarMenus = openMenus => {
  if (openMenus.size === 0) {
    window.localStorage.removeItem(sidebarMenuStorageKey)
    return
  }

  window.localStorage.setItem(sidebarMenuStorageKey, JSON.stringify(Array.from(openMenus)))
}

const bindSidebarShells = (root = document) => {
  root.querySelectorAll(".nac-app-navigation:not([data-sidebar-shell-bound])").forEach(shell => {
    shell.dataset.sidebarShellBound = "true"

    const toggle = shell.querySelector("[data-sidebar-shell-toggle]")
    const sidebar = shell.querySelector("aside")

    if (!toggle || !sidebar) return

    toggle.addEventListener("click", () => {
      const isOpen = shell.dataset.sidebarShellOpen === "true"
      shell.dataset.sidebarShellOpen = isOpen ? "false" : "true"
      toggle.setAttribute("aria-expanded", isOpen ? "false" : "true")
    })
  })
}

const addSidebarMenuAndParents = (openMenus, menu) => {
  let menuToOpen = menu

  while (menuToOpen) {
    openMenus.add(menuToOpen.dataset.sidebarMenu)
    menuToOpen = menuToOpen.parentElement?.closest("details[data-sidebar-menu]")
  }
}

const sidebarMenuShouldBeOpen = (menu, openMenus) => {
  if (openMenus.has(menu.dataset.sidebarMenu)) return true

  return Array.from(menu.querySelectorAll("details[data-sidebar-menu]")).some(childMenu => {
    return openMenus.has(childMenu.dataset.sidebarMenu)
  })
}

const resetSidebarItem = item => {
  item.classList.remove(sidebarActiveClass)
  item.removeAttribute("aria-current")

  const indicator = item.querySelector("[data-sidebar-active-indicator]")
  if (indicator) indicator.remove()
}

const activateSidebarItem = item => {
  item.classList.add(sidebarActiveClass)
  item.setAttribute("aria-current", "page")

  if (!item.querySelector("[data-sidebar-active-indicator]")) {
    const indicator = document.createElement("span")
    indicator.dataset.sidebarActiveIndicator = "true"
    indicator.className = "nac-sidebar-active-indicator"
    item.appendChild(indicator)
  }
}

const linkMatchesCurrentPath = link => {
  const href = link.getAttribute("href")
  if (!href || href === "#") return false

  const url = new URL(href, window.location.origin)
  const currentPath = window.location.pathname

  return currentPath === url.pathname || (url.pathname !== "/" && currentPath.startsWith(`${url.pathname}/`))
}

const updateSidebarActiveState = (sidebar, clickedLink = null) => {
  const links = Array.from(sidebar.querySelectorAll("nav a[href], aside > div a[href]"))
  const summaries = Array.from(sidebar.querySelectorAll("details[data-sidebar-menu] > summary"))
  const activeLink = clickedLink || links.find(linkMatchesCurrentPath)

  links.forEach(resetSidebarItem)
  summaries.forEach(resetSidebarItem)

  if (!activeLink) return

  activateSidebarItem(activeLink)

  let menu = activeLink.closest("details[data-sidebar-menu]")
  while (menu) {
    activateSidebarItem(menu.querySelector("summary"))
    menu = menu.parentElement?.closest("details[data-sidebar-menu]")
  }
}

const restoreSidebarOpenMenus = sidebar => {
  const openMenus = readOpenSidebarMenus()

  sidebar.querySelectorAll("details[data-sidebar-menu]").forEach(menu => {
    menu.open = sidebarMenuShouldBeOpen(menu, openMenus)
  })
}

const bindSidebarMenus = (root = document) => {
  root.querySelectorAll("aside:not([data-sidebar-bound])").forEach(sidebar => {
    sidebar.dataset.sidebarBound = "true"

    const menus = Array.from(sidebar.querySelectorAll("details[data-sidebar-menu]"))
    const openMenus = readOpenSidebarMenus()

    menus.forEach(menu => {
      menu.open = sidebarMenuShouldBeOpen(menu, openMenus)

      menu.addEventListener("toggle", event => {
        if (event.target !== menu) return

        const openMenus = readOpenSidebarMenus()

        if (menu.open) {
          addSidebarMenuAndParents(openMenus, menu)
        } else if (sidebarIsNavigating) {
          return
        } else {
          openMenus.delete(menu.dataset.sidebarMenu)
        }

        writeOpenSidebarMenus(openMenus)
        updateSidebarActiveState(sidebar)
      })
    })

    sidebar.querySelectorAll("a[href]").forEach(link => {
      link.addEventListener("click", event => {
        const menu = link.closest("details[data-sidebar-menu]")

        if (menu) {
          sidebarIsNavigating = true
          const openMenus = readOpenSidebarMenus()
          addSidebarMenuAndParents(openMenus, menu)
          writeOpenSidebarMenus(openMenus)
        }

        updateSidebarActiveState(sidebar, link)

        if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || link.target === "_blank") {
          sidebarIsNavigating = false
        } else {
          window.setTimeout(() => {
            sidebarIsNavigating = false
          }, 1500)
        }
      })
    })

    updateSidebarActiveState(sidebar)
  })
}

const closeDashboardMenus = (except = null) => {
  document.querySelectorAll("[data-dashboard-menu-root]").forEach(root => {
    if (root === except) return

    const button = root.querySelector("[data-dashboard-menu-toggle]")
    const panel = root.querySelector("[data-dashboard-menu-panel]")

    if (!button || !panel) return

    panel.hidden = true
    button.setAttribute("aria-expanded", "false")
  })
}

const openDashboardMenu = root => {
  const button = root.querySelector("[data-dashboard-menu-toggle]")
  const panel = root.querySelector("[data-dashboard-menu-panel]")

  if (!button || !panel) return

  closeDashboardMenus(root)
  panel.hidden = false
  button.setAttribute("aria-expanded", "true")

  const searchInput = panel.querySelector("[data-dashboard-search-input]")
  if (searchInput) window.setTimeout(() => searchInput.focus(), 0)
}

const bindDashboardSearch = root => {
  const form = root.querySelector("[data-dashboard-search-form]")
  const input = root.querySelector("[data-dashboard-search-input]")
  const results = root.querySelector("[data-dashboard-search-results]")
  const empty = root.querySelector("[data-dashboard-search-empty]")

  if (!form || !input || root.dataset.dashboardSearchBound) return

  root.dataset.dashboardSearchBound = "true"

  const endpoint = root.dataset.dashboardSearchEndpoint
  const sourceSelector = root.dataset.dashboardSearchSource

  if (sourceSelector && results && !results.querySelector("[data-dashboard-search-item]")) {
    document.querySelectorAll(sourceSelector).forEach(link => {
      const label = link.textContent.replace(/\s+/g, " ").trim()
      const href = link.getAttribute("href")

      if (!label || !href || href === "#") return

      const item = document.createElement("a")
      item.href = href
      item.className = "flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#252b50] transition hover:bg-[#f5f7ff]"
      item.dataset.dashboardSearchItem = ""
      item.textContent = label
      results.insertBefore(item, empty || null)
    })
  }

  const staticItems = Array.from(root.querySelectorAll("[data-dashboard-search-item]"))
  let dynamicItems = []
  let searchTimeout
  let searchController

  const resultClassName = "flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#252b50] transition hover:bg-[#f5f7ff]"

  const clearDynamicItems = () => {
    dynamicItems.forEach(item => item.remove())
    dynamicItems = []
  }

  const buildResultItem = result => {
    const item = document.createElement("a")
    item.href = result.path || "#"
    item.className = resultClassName
    item.dataset.dashboardSearchItem = ""
    item.dataset.dashboardSearchDynamic = ""

    const copy = document.createElement("span")
    copy.className = "min-w-0"

    const title = document.createElement("span")
    title.className = "block truncate"
    title.textContent = result.title || "Search result"

    const subtitle = document.createElement("span")
    subtitle.className = "block truncate text-xs font-semibold text-[#8d93b1]"
    subtitle.textContent = [result.type, result.subtitle].filter(Boolean).join(" - ")

    copy.append(title, subtitle)
    item.append(copy)

    return item
  }

  const renderDynamicResults = resultsList => {
    clearDynamicItems()

    dynamicItems = resultsList
      .filter(result => result && result.path)
      .map(buildResultItem)

    dynamicItems.forEach(item => results.insertBefore(item, empty || null))
  }

  const filterItems = () => {
    const query = input.value.trim().toLowerCase()
    let visibleCount = 0

    staticItems.forEach(item => {
      const visible = query === "" || item.textContent.toLowerCase().includes(query)
      item.hidden = !visible
      if (visible) visibleCount += 1
    })

    if (empty) empty.classList.toggle("hidden", visibleCount > 0)
  }

  const searchEndpoint = () => {
    const query = input.value.trim()

    if (!endpoint || query.length < 2) {
      if (searchController) searchController.abort()
      clearDynamicItems()
      filterItems()
      return
    }

    staticItems.forEach(item => {
      item.hidden = true
    })

    if (empty) {
      empty.textContent = "Searching..."
      empty.classList.remove("hidden")
    }

    if (searchController) searchController.abort()
    searchController = new AbortController()

    window.fetch(`${endpoint}?q=${encodeURIComponent(query)}`, {
      credentials: "same-origin",
      signal: searchController.signal,
    })
      .then(response => (response.ok ? response.json() : {results: []}))
      .then(data => {
        const resultsList = Array.isArray(data.results) ? data.results : []
        renderDynamicResults(resultsList)

        if (empty) {
          empty.textContent = "No matching results."
          empty.classList.toggle("hidden", resultsList.length > 0)
        }
      })
      .catch(error => {
        if (error.name === "AbortError") return
        renderDynamicResults([])
        if (empty) {
          empty.textContent = "No matching results."
          empty.classList.remove("hidden")
        }
      })
  }

  input.addEventListener("input", () => {
    window.clearTimeout(searchTimeout)
    searchTimeout = window.setTimeout(searchEndpoint, 180)
  })

  form.addEventListener("submit", event => {
    event.preventDefault()

    const items = dynamicItems.length > 0 ? dynamicItems : staticItems
    const firstMatch = items.find(item => !item.hidden)
    if (firstMatch) window.location.assign(firstMatch.href)
  })

  filterItems()
}

const bindDashboardMenus = (root = document) => {
  root.querySelectorAll("[data-dashboard-menu-root]:not([data-dashboard-menu-bound])").forEach(menuRoot => {
    menuRoot.dataset.dashboardMenuBound = "true"

    const button = menuRoot.querySelector("[data-dashboard-menu-toggle]")
    const panel = menuRoot.querySelector("[data-dashboard-menu-panel]")

    if (!button || !panel) return

    button.addEventListener("click", event => {
      event.stopPropagation()

      if (panel.hidden) {
        openDashboardMenu(menuRoot)
      } else {
        closeDashboardMenus()
      }
    })

    panel.addEventListener("click", event => event.stopPropagation())
    bindDashboardSearch(menuRoot)
  })
}

const bindMembershipAnalysisForms = (root = document) => {
  root.querySelectorAll("[data-membership-analysis-form]:not([data-membership-analysis-bound])").forEach(form => {
    form.dataset.membershipAnalysisBound = "true"
    form.querySelector("select")?.addEventListener("change", () => form.requestSubmit())
  })
}

bindSidebarShells()
bindSidebarMenus()
bindDashboardMenus()
bindMembershipAnalysisForms()

document.addEventListener("click", () => closeDashboardMenus())

document.addEventListener("keydown", event => {
  if (event.key === "Escape") closeDashboardMenus()
})

window.addEventListener("phx:page-loading-start", () => {
  sidebarIsNavigating = true
})

window.addEventListener("phx:page-loading-stop", () => {
  document.querySelectorAll("aside[data-sidebar-bound]").forEach(sidebar => {
    restoreSidebarOpenMenus(sidebar)
    updateSidebarActiveState(sidebar)
  })

  bindDashboardMenus()
  bindMembershipAnalysisForms()
  sidebarIsNavigating = false
})

new MutationObserver(mutations => {
  mutations.forEach(({addedNodes}) => {
    addedNodes.forEach(node => {
      if (node.nodeType === Node.ELEMENT_NODE) {
        bindAutoDismissFlashes(node)
        bindSidebarShells(node)
        bindSidebarMenus(node)
        bindDashboardMenus(node)
        bindMembershipAnalysisForms(node)
        bindPrintTargetButtons(node)
      }
    })
  })
}).observe(document.body, {childList: true, subtree: true})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}
