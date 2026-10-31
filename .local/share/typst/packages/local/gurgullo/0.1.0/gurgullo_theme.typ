#import "@preview/touying:0.7.4": *

// This theme is based on touying's dewdrop:
// https://github.com/touying-typ/touying/blob/main/themes/dewdrop.typ

#let gurgullo-header(self) = {
  if self.store.navigation == "mini-slides" {
    set text(size: 18pt)
    components.mini-slides(
      self: self,
      fill: self.colors.primary,
      alpha: self.store.alpha,
      display-section: self.store.mini-slides.at(
        "display-section",
        default: false,
      ),
      display-subsection: self.store.mini-slides.at(
        "display-subsection",
        default: true,
      ),
      linebreaks: self.store.mini-slides.at("linebreaks", default: true),
      short-heading: self.store.mini-slides.at("short-heading", default: true),
      inline: self.store.mini-slides.at("inline", default: false),
    )
  } else {
    set align(bottom)
    set text(size: 16pt, fill: self.colors.neutral-darkest.lighten(40%), weight: "medium")
    pad(x: 40pt, utils.call-or-display(self, self.store.header),)
  }
}

#let gurgullo-footer(self) = {
  set align(bottom)
  pad(x: self.store.mini-slides.x, bottom: .8em,
  components.left-and-right(
    text(fill: self.colors.neutral-darkest.lighten(40%), size: 15pt, utils.call-or-display(
      self,
      self.store.footer,
    )),
    text(fill: self.colors.neutral-darkest.lighten(20%), size: 15pt, utils.call-or-display(
      self,
      self.store.footer-right,
    )),
  ),
  )
  if self.store.footer-progress {
    place(bottom, components.progress-bar(
      height: 2pt,
      self.colors.primary,
      self.colors.neutral-light,
    ))
  }
}

/// Default slide function for the presentation.
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - repeat (int, auto): The number of subslides. Default is `auto`, which means touying will automatically calculate the number of subslides.
///
///   The `repeat` argument is necessary when you use `#slide(repeat: 3, self => [ .. ])` style code to create a slide. The callback-style `uncover` and `only` cannot be detected by touying automatically.
///
/// - setting (function): The setting of the slide. You can use it to add some set/show rules for the slide.
///
/// - composer (function, array): The composer of the slide. You can use it to set the layout of the slide.
///
///   For example, `#slide(composer: (1fr, 2fr, 1fr))[A][B][C]` to split the slide into three parts. The first and the last parts will take 1/4 of the slide, and the second part will take 1/2 of the slide.
///
///   If you pass a non-function value like `(1fr, 2fr, 1fr)`, it will be assumed to be the first argument of the `cols` function.
///
///   The `cols` function is a simple wrapper of the `grid` function. It means you can use the `grid.cell(colspan: 2, ..)` to make the cell take 2 columns.
///
///   For example, `#slide(composer: 2)[A][B][#grid.cell(colspan: 2)[Footer]]` will make the `Footer` cell take 2 columns.
///
///   If you want to customize the composer, you can pass a function to the `composer` argument. The function should receive the contents of the slide and return the content of the slide, like `#slide(composer: grid.with(columns: 2))[A][B]`.
///
/// - bodies (array): The contents of the slide. You can call the `slide` function with syntax like `#slide[A][B][C]` to create a slide.
#let slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(
    self,
    config-page(
      header: gurgullo-header,
      footer: gurgullo-footer,
    ),
    config-common(subslide-preamble: self.store.subslide-preamble),
  )
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: setting,
    composer: composer,
    ..bodies,
  )
})


/// Title slide for the presentation. You should update the information in the `config-info` function. You can also pass the information directly to the `title-slide` function.
///
/// Example:
///
/// ```typst
/// #show: gurgullo-theme.with(
///   config-info(
///     title: [Title],
///     logo: emoji.city,
///   ),
/// )
///
/// #title-slide(subtitle: [Subtitle], extra: [Extra information])
/// ```
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - extra (string, none): The extra information you want to display on the title slide.
#let title-slide(
  config: (:),
  background: none,
  extra: none,
  ..args,
) = touying-slide-wrapper(self => {
    let bg = if type(background) == str {
      image(background, width: 100%)
    } else {
      background
    }
  self = utils.merge-dicts(
    self,
    config-page(
      margin: 0em,
      background: if bg != none { place(bottom, bg) },
    ),
    config,
  )
  let info = self.info + args.named()
  let body = {
    set text(fill: self.colors.neutral-darkest)
    set align(horizon)
    block(
      width: 100%,
      inset: 2em,
      {
        block(below: 2em,
        text(size: 36pt, fill: self.colors.primary,
          weight: "semibold",
          info.title,
        ))

        if info.subtitle != none {
          block(below: 4em,
                text(size: 24pt, fill: self.colors.primary.lighten(40%), weight: "semibold", info.subtitle)
          )
        }

        set text(size: 18pt, weight: "regular")

        if info.author != none {
          block(spacing: 1.5em, info.author)
        }
        if info.date != none {
          block(spacing: 1em, text(weight: "light", utils.display-info-date(self)))
        }
        if info.institution != none {
          block(spacing: 1em, info.institution)
        }
        if info.contact != none {
          block(spacing: 1em, info.contact)
        }
        if extra != none {
          block(spacing: 1em, extra)
        }
      },
    )
  }
  touying-slide(self: self, body)
})


/// Outline slide for the presentation.
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - title (string): The title of the slide. Default is `utils.i18n-outline-title`.
#let outline-slide(
  config: (:),
  title: utils.i18n-outline-title,
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-page(
      footer: gurgullo-footer,
    ),
  )
  touying-slide(
    self: self,
    config: config,
    place(hide(heading(
      //place invisible heading so that the title is discoverable via get-current-heading
      level: self.slide-level,
      utils.call-or-display(self, title),
      bookmarked: false,
      outlined: false,
      numbering: none,
    )))
      + components.adaptive-columns(
        start: text(
          24pt,
          fill: self.colors.primary,
          weight: "bold",
          utils.call-or-display(self, title),
        ),
        text(
          16pt, // or 20pt
          fill: self.colors.neutral-darkest,
          outline(title: none, indent: 1em, depth: self.slide-level, ..args),
        ),
      ),
  )
})


/// New section slide for the presentation. You can update it by updating the `new-section-slide-fn` argument for `config-common` function.
///
/// Example: `config-common(new-section-slide-fn: new-section-slide.with(numbered: false))`
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - title (string): The title of the slide. Default is `utils.i18n-outline-title`.
///
/// - body (array): The contents of the slide.
#let new-section-slide(
  config: (:),
  title: utils.i18n-outline-title,
  ..args,
  body,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-page(
      footer: gurgullo-footer,
    ),
  )
  let setting(title, args, body) = {
    components.adaptive-columns(
      start: text(
        1.2em,
        fill: self.colors.primary,
        weight: "bold",
        utils.call-or-display(self, title),
      ),
      text(
        fill: self.colors.neutral-darkest,
        body,
        components.progressive-outline(
          alpha: self.store.alpha,
          title: none,
          indent: 1em,
          depth: self.slide-level,
          ..args,
        ),
      ),
    )
    body
  }

  touying-slide(
    self: self,
    config: config,
    setting: setting.with(title, args),
    body,
  )
})


/// Focus on some content.
///
/// Example: `#focus-slide[Wake up!]`
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
#let focus-slide(config: (:), background: none, body) = touying-slide-wrapper(self => {
  let bg = if type(background) == str {
    image(background, width: 100%)   // path relative to the theme file
  } else {
    background                       // content, or none
  }
  self = utils.merge-dicts(
    self,
    config,
    config-common(freeze-slide-counter: true),
    // 3em: was 2em scaled by the focus text's own `set text(size: 1.5em)`.
    config-page(
      fill: self.colors.primary, margin: 3em,
      background: if bg != none { place(bottom, bg) },
    ),
  )
  touying-slide(
    self: self,
    config: config,
    setting: it => align(
      horizon + center,
      text(fill: self.colors.neutral-lightest, size: 2.5em, it),
    ),
    body,
  )
})
/// Speaker-note panel for this theme. Only styling; `touying-notes` does the layout.
#let notes(self: none, ..args) = touying-notes(
  self: self,
  header: self => pad(x: 32pt, y: 16pt, text(
    fill: self.colors.neutral-lightest,
    utils.display-current-heading(depth: self.slide-level),
  )),
  header-fill: self.colors.primary,
  fill: self.colors.neutral-light,
  ..args,
)




/// Touying gurgullo theme.
///
/// Example:
///
/// ```typst
/// #show: gurgullo-theme.with(aspect-ratio: "16-9", config-colors(primary: blue))
/// ```
///
/// The default colors:
///
/// ```typ
/// config-colors(
///   neutral-darkest: rgb("#000000"),
///   neutral-dark: rgb("#202020"),
///   neutral-light: rgb("#f3f3f3"),
///   neutral-lightest: rgb("#ffffff"),
///   primary: rgb("#0c4842"),
/// )
/// ```
///
/// - aspect-ratio (string): The aspect ratio of the slides. Default is `16-9`.
///
/// - navigation (string): The navigation of the slides. You can choose from `"mini-slides"`, and `none`. Default is `"mini-slides"`.
///
/// - mini-slides (dictionary): The configuration of the mini-slides. You can set the height, x, display-section, display-subsection, and short-heading of the mini-slides. Default is `(height: 4em, x: 2em, display-section: false, display-subsection: true, linebreaks: true, short-heading: true)`.
///   - height (length): The height of the mini-slides.
///   - x (length): The x position of the mini-slides.
///   - display-section (boolean): Whether the slides of sections are displayed in the mini-slides.
///   - display-subsection (boolean): Whether the slides of subsections are displayed in the mini-slides.
///   - linebreaks (boolean): Whether line breaks are in between links for sections and subsections in the mini-slides.
///   - short-heading (boolean): Whether the mini-slides are short. Default is `true`.
///   - inline (boolean): Whether the mini-slides are displayed right after the section or subsection link, or on a new line. Default is `false`.
///
/// - footer (content, function): The footer of the slides. Default is `none`.
///
/// - footer-right (content, function): The right part of the footer. Default is `context utils.slide-counter.display() + " / " + utils.last-slide-number`.
///
/// - primary (color): The primary color of the slides. Default is `rgb("#0c4842")`.
///
/// - alpha (fraction, float): The alpha of transparency. Default is `60%`.
///
/// - subslide-preamble (content, function): The preamble of the subslide. Default is `self => block(text(1.2em, weight: "bold", fill: self.colors.primary, utils.display-current-heading(depth: self.slide-level)))`.
#let gurgullo-theme(
  aspect-ratio: "16-9",
  navigation: "mini-slides",
  mini-slides: (
    height: 4em,
    x: 2em,
    display-section: false,
    display-subsection: true,
    inline: false,
    linebreaks: false,
    short-heading: true,
  ),
  header: self => utils.display-current-heading(
    setting: utils.fit-to-width.with(grow: false, 100%),
    level: 1,
    depth: self.slide-level,
  ),
  footer: none,
  footer-right: context utils.slide-counter.display(),
//    + " / "
//    + utils.last-slide-number,
  footer-progress: false,
  primary: rgb("#1f1f1f"),
  alpha: 60%,
  subslide-preamble: self => block(
    text(
      24pt,
      weight: "bold",
      fill: self.colors.primary,
      utils.display-current-heading(depth: self.slide-level, style: auto),
    ),
  ),
  ..args,
  body,
) = {
  mini-slides = utils.merge-dicts(
    (
      height: 4em,
      x: 2em,
      display-section: false,
      display-subsection: true,
      inline: false,
      linebreaks: false,
      short-heading: true,
    ),
    mini-slides,
  )
  set text(size: 16pt, weight: "regular")
  set par(justify: true)

  show: touying-slides.with(
    config-page(
      ..utils.page-args-from-aspect-ratio(aspect-ratio),
      header-ascent: 18pt,
      footer-descent: 0em,
      margin: if navigation == "mini-slides" {
        (top: 56pt, bottom: 40pt, x: mini-slides.x)
      } else {
        (top: 56pt, bottom: 40pt, x: mini-slides.x)
      },
    ),
    config-common(
      slide-fn: slide,
      notes-fn: notes,
      new-section-slide-fn: none,
    ),
    config-methods(
      init: (self: none, body) => {
        show heading: set text(self.colors.primary)

        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      primary: primary,
      neutral-darkest: rgb("#1f1f1f"),
      neutral-dark: rgb("#202020"),
      neutral-light: rgb("#a5a5a5"),
      neutral-lightest: rgb("#f2f2f2"),
      accented: rgb("#e75f4d")
    ),
    // save the variables for later use
    config-store(
      navigation: navigation,
      mini-slides: mini-slides,
      header: header,
      footer: footer,
      footer-right: footer-right,
      footer-progress: footer-progress,
      alpha: alpha,
      subslide-preamble: subslide-preamble,
    ),
    ..args,
  )

  body
}
