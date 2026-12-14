// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

#if os(macOS)
  import AppKit
#elseif os(iOS)
  import UIKit
#elseif os(tvOS) || os(watchOS)
  import UIKit
#endif
#if canImport(SwiftUI)
  import SwiftUI
#endif

// Deprecated typealiases
@available(*, deprecated, renamed: "ColorAsset.Color", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetColorTypeAlias = ColorAsset.Color
@available(*, deprecated, renamed: "ImageAsset.Image", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetImageTypeAlias = ImageAsset.Image

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Asset Catalogs

// swiftlint:disable identifier_name line_length nesting type_body_length type_name
internal enum Asset {
  internal enum BackgroundColor {
    internal static let glassDark = ColorAsset(name: "GlassDark")
    internal static let endGradient = ColorAsset(name: "endGradient")
    internal static let startGradient = ColorAsset(name: "startGradient")
    internal static let backgroundPrimary = ColorAsset(name: "backgroundPrimary")
    internal static let blackPrimary = ColorAsset(name: "blackPrimary")
    internal static let blueNew = ColorAsset(name: "blueNew")
    internal static let darkBlue = ColorAsset(name: "darkBlue")
    internal static let gray = ColorAsset(name: "gray")
    internal static let gray1 = ColorAsset(name: "gray1")
    internal static let gray2 = ColorAsset(name: "gray2")
    internal static let gray3 = ColorAsset(name: "gray3")
    internal static let gray4 = ColorAsset(name: "gray4")
    internal static let grayLight = ColorAsset(name: "grayLight")
    internal static let whitePrimary = ColorAsset(name: "whitePrimary")
  }
  internal enum Images {
    internal static let accentColor = ColorAsset(name: "AccentColor")
    internal static let authorizationBackground = ImageAsset(name: "authorization_background")
    internal static let menuBackground = ImageAsset(name: "menu_background")
    internal static let referralBackground = ImageAsset(name: "referral_background")
    internal static let routingOnboardBackground = ImageAsset(name: "routing_onboard_background")
    internal enum Dashboard {
      internal static let figureConnected = ImageAsset(name: "Dashboard/figure_connected")
      internal static let figureDisconnected = ImageAsset(name: "Dashboard/figure_disconnected")
    }
    internal enum Flags {
      internal static let ad = ImageAsset(name: "Flags/ad")
      internal static let ae = ImageAsset(name: "Flags/ae")
      internal static let af = ImageAsset(name: "Flags/af")
      internal static let ag = ImageAsset(name: "Flags/ag")
      internal static let ai = ImageAsset(name: "Flags/ai")
      internal static let al = ImageAsset(name: "Flags/al")
      internal static let am = ImageAsset(name: "Flags/am")
      internal static let ao = ImageAsset(name: "Flags/ao")
      internal static let aq = ImageAsset(name: "Flags/aq")
      internal static let ar = ImageAsset(name: "Flags/ar")
      internal static let `as` = ImageAsset(name: "Flags/as")
      internal static let at = ImageAsset(name: "Flags/at")
      internal static let au = ImageAsset(name: "Flags/au")
      internal static let aw = ImageAsset(name: "Flags/aw")
      internal static let ax = ImageAsset(name: "Flags/ax")
      internal static let az = ImageAsset(name: "Flags/az")
      internal static let ba = ImageAsset(name: "Flags/ba")
      internal static let bb = ImageAsset(name: "Flags/bb")
      internal static let bd = ImageAsset(name: "Flags/bd")
      internal static let be = ImageAsset(name: "Flags/be")
      internal static let bf = ImageAsset(name: "Flags/bf")
      internal static let bg = ImageAsset(name: "Flags/bg")
      internal static let bh = ImageAsset(name: "Flags/bh")
      internal static let bi = ImageAsset(name: "Flags/bi")
      internal static let bj = ImageAsset(name: "Flags/bj")
      internal static let bl = ImageAsset(name: "Flags/bl")
      internal static let bm = ImageAsset(name: "Flags/bm")
      internal static let bn = ImageAsset(name: "Flags/bn")
      internal static let bo = ImageAsset(name: "Flags/bo")
      internal static let bq = ImageAsset(name: "Flags/bq")
      internal static let br = ImageAsset(name: "Flags/br")
      internal static let bs = ImageAsset(name: "Flags/bs")
      internal static let bt = ImageAsset(name: "Flags/bt")
      internal static let bv = ImageAsset(name: "Flags/bv")
      internal static let bw = ImageAsset(name: "Flags/bw")
      internal static let by = ImageAsset(name: "Flags/by")
      internal static let bz = ImageAsset(name: "Flags/bz")
      internal static let ca = ImageAsset(name: "Flags/ca")
      internal static let cc = ImageAsset(name: "Flags/cc")
      internal static let cd = ImageAsset(name: "Flags/cd")
      internal static let cf = ImageAsset(name: "Flags/cf")
      internal static let cg = ImageAsset(name: "Flags/cg")
      internal static let ch = ImageAsset(name: "Flags/ch")
      internal static let ci = ImageAsset(name: "Flags/ci")
      internal static let ck = ImageAsset(name: "Flags/ck")
      internal static let cl = ImageAsset(name: "Flags/cl")
      internal static let cm = ImageAsset(name: "Flags/cm")
      internal static let cn = ImageAsset(name: "Flags/cn")
      internal static let co = ImageAsset(name: "Flags/co")
      internal static let cr = ImageAsset(name: "Flags/cr")
      internal static let cu = ImageAsset(name: "Flags/cu")
      internal static let cv = ImageAsset(name: "Flags/cv")
      internal static let cw = ImageAsset(name: "Flags/cw")
      internal static let cx = ImageAsset(name: "Flags/cx")
      internal static let cy = ImageAsset(name: "Flags/cy")
      internal static let cz = ImageAsset(name: "Flags/cz")
      internal static let de = ImageAsset(name: "Flags/de")
      internal static let dj = ImageAsset(name: "Flags/dj")
      internal static let dk = ImageAsset(name: "Flags/dk")
      internal static let dm = ImageAsset(name: "Flags/dm")
      internal static let `do` = ImageAsset(name: "Flags/do")
      internal static let dz = ImageAsset(name: "Flags/dz")
      internal static let ec = ImageAsset(name: "Flags/ec")
      internal static let ee = ImageAsset(name: "Flags/ee")
      internal static let eg = ImageAsset(name: "Flags/eg")
      internal static let eh = ImageAsset(name: "Flags/eh")
      internal static let er = ImageAsset(name: "Flags/er")
      internal static let es = ImageAsset(name: "Flags/es")
      internal static let et = ImageAsset(name: "Flags/et")
      internal static let eu = ImageAsset(name: "Flags/eu")
      internal static let fi = ImageAsset(name: "Flags/fi")
      internal static let fj = ImageAsset(name: "Flags/fj")
      internal static let fk = ImageAsset(name: "Flags/fk")
      internal static let fm = ImageAsset(name: "Flags/fm")
      internal static let fo = ImageAsset(name: "Flags/fo")
      internal static let fr = ImageAsset(name: "Flags/fr")
      internal static let ga = ImageAsset(name: "Flags/ga")
      internal static let gbEng = ImageAsset(name: "Flags/gb-eng")
      internal static let gbNir = ImageAsset(name: "Flags/gb-nir")
      internal static let gbSct = ImageAsset(name: "Flags/gb-sct")
      internal static let gbWls = ImageAsset(name: "Flags/gb-wls")
      internal static let gb = ImageAsset(name: "Flags/gb")
      internal static let gd = ImageAsset(name: "Flags/gd")
      internal static let ge = ImageAsset(name: "Flags/ge")
      internal static let gf = ImageAsset(name: "Flags/gf")
      internal static let gg = ImageAsset(name: "Flags/gg")
      internal static let gh = ImageAsset(name: "Flags/gh")
      internal static let gi = ImageAsset(name: "Flags/gi")
      internal static let gl = ImageAsset(name: "Flags/gl")
      internal static let gm = ImageAsset(name: "Flags/gm")
      internal static let gn = ImageAsset(name: "Flags/gn")
      internal static let gp = ImageAsset(name: "Flags/gp")
      internal static let gq = ImageAsset(name: "Flags/gq")
      internal static let gr = ImageAsset(name: "Flags/gr")
      internal static let gs = ImageAsset(name: "Flags/gs")
      internal static let gt = ImageAsset(name: "Flags/gt")
      internal static let gu = ImageAsset(name: "Flags/gu")
      internal static let gw = ImageAsset(name: "Flags/gw")
      internal static let gy = ImageAsset(name: "Flags/gy")
      internal static let hk = ImageAsset(name: "Flags/hk")
      internal static let hm = ImageAsset(name: "Flags/hm")
      internal static let hn = ImageAsset(name: "Flags/hn")
      internal static let hr = ImageAsset(name: "Flags/hr")
      internal static let ht = ImageAsset(name: "Flags/ht")
      internal static let hu = ImageAsset(name: "Flags/hu")
      internal static let id = ImageAsset(name: "Flags/id")
      internal static let ie = ImageAsset(name: "Flags/ie")
      internal static let il = ImageAsset(name: "Flags/il")
      internal static let im = ImageAsset(name: "Flags/im")
      internal static let `in` = ImageAsset(name: "Flags/in")
      internal static let io = ImageAsset(name: "Flags/io")
      internal static let iq = ImageAsset(name: "Flags/iq")
      internal static let ir = ImageAsset(name: "Flags/ir")
      internal static let `is` = ImageAsset(name: "Flags/is")
      internal static let it = ImageAsset(name: "Flags/it")
      internal static let je = ImageAsset(name: "Flags/je")
      internal static let jm = ImageAsset(name: "Flags/jm")
      internal static let jo = ImageAsset(name: "Flags/jo")
      internal static let jp = ImageAsset(name: "Flags/jp")
      internal static let ke = ImageAsset(name: "Flags/ke")
      internal static let kg = ImageAsset(name: "Flags/kg")
      internal static let kh = ImageAsset(name: "Flags/kh")
      internal static let ki = ImageAsset(name: "Flags/ki")
      internal static let km = ImageAsset(name: "Flags/km")
      internal static let kn = ImageAsset(name: "Flags/kn")
      internal static let kp = ImageAsset(name: "Flags/kp")
      internal static let kr = ImageAsset(name: "Flags/kr")
      internal static let kw = ImageAsset(name: "Flags/kw")
      internal static let ky = ImageAsset(name: "Flags/ky")
      internal static let kz = ImageAsset(name: "Flags/kz")
      internal static let la = ImageAsset(name: "Flags/la")
      internal static let lb = ImageAsset(name: "Flags/lb")
      internal static let lc = ImageAsset(name: "Flags/lc")
      internal static let li = ImageAsset(name: "Flags/li")
      internal static let lk = ImageAsset(name: "Flags/lk")
      internal static let lr = ImageAsset(name: "Flags/lr")
      internal static let ls = ImageAsset(name: "Flags/ls")
      internal static let lt = ImageAsset(name: "Flags/lt")
      internal static let lu = ImageAsset(name: "Flags/lu")
      internal static let lv = ImageAsset(name: "Flags/lv")
      internal static let ly = ImageAsset(name: "Flags/ly")
      internal static let ma = ImageAsset(name: "Flags/ma")
      internal static let mc = ImageAsset(name: "Flags/mc")
      internal static let md = ImageAsset(name: "Flags/md")
      internal static let me = ImageAsset(name: "Flags/me")
      internal static let mf = ImageAsset(name: "Flags/mf")
      internal static let mg = ImageAsset(name: "Flags/mg")
      internal static let mh = ImageAsset(name: "Flags/mh")
      internal static let mk = ImageAsset(name: "Flags/mk")
      internal static let ml = ImageAsset(name: "Flags/ml")
      internal static let mm = ImageAsset(name: "Flags/mm")
      internal static let mn = ImageAsset(name: "Flags/mn")
      internal static let mo = ImageAsset(name: "Flags/mo")
      internal static let mp = ImageAsset(name: "Flags/mp")
      internal static let mq = ImageAsset(name: "Flags/mq")
      internal static let mr = ImageAsset(name: "Flags/mr")
      internal static let ms = ImageAsset(name: "Flags/ms")
      internal static let mt = ImageAsset(name: "Flags/mt")
      internal static let mu = ImageAsset(name: "Flags/mu")
      internal static let mv = ImageAsset(name: "Flags/mv")
      internal static let mw = ImageAsset(name: "Flags/mw")
      internal static let mx = ImageAsset(name: "Flags/mx")
      internal static let my = ImageAsset(name: "Flags/my")
      internal static let mz = ImageAsset(name: "Flags/mz")
      internal static let na = ImageAsset(name: "Flags/na")
      internal static let nc = ImageAsset(name: "Flags/nc")
      internal static let ne = ImageAsset(name: "Flags/ne")
      internal static let nf = ImageAsset(name: "Flags/nf")
      internal static let ng = ImageAsset(name: "Flags/ng")
      internal static let ni = ImageAsset(name: "Flags/ni")
      internal static let nl = ImageAsset(name: "Flags/nl")
      internal static let no = ImageAsset(name: "Flags/no")
      internal static let np = ImageAsset(name: "Flags/np")
      internal static let nr = ImageAsset(name: "Flags/nr")
      internal static let nu = ImageAsset(name: "Flags/nu")
      internal static let nz = ImageAsset(name: "Flags/nz")
      internal static let om = ImageAsset(name: "Flags/om")
      internal static let pa = ImageAsset(name: "Flags/pa")
      internal static let pe = ImageAsset(name: "Flags/pe")
      internal static let pf = ImageAsset(name: "Flags/pf")
      internal static let pg = ImageAsset(name: "Flags/pg")
      internal static let ph = ImageAsset(name: "Flags/ph")
      internal static let pk = ImageAsset(name: "Flags/pk")
      internal static let pl = ImageAsset(name: "Flags/pl")
      internal static let pm = ImageAsset(name: "Flags/pm")
      internal static let pn = ImageAsset(name: "Flags/pn")
      internal static let pr = ImageAsset(name: "Flags/pr")
      internal static let ps = ImageAsset(name: "Flags/ps")
      internal static let pt = ImageAsset(name: "Flags/pt")
      internal static let pw = ImageAsset(name: "Flags/pw")
      internal static let py = ImageAsset(name: "Flags/py")
      internal static let qa = ImageAsset(name: "Flags/qa")
      internal static let re = ImageAsset(name: "Flags/re")
      internal static let ro = ImageAsset(name: "Flags/ro")
      internal static let rs = ImageAsset(name: "Flags/rs")
      internal static let ru = ImageAsset(name: "Flags/ru")
      internal static let rw = ImageAsset(name: "Flags/rw")
      internal static let sa = ImageAsset(name: "Flags/sa")
      internal static let sb = ImageAsset(name: "Flags/sb")
      internal static let sc = ImageAsset(name: "Flags/sc")
      internal static let sd = ImageAsset(name: "Flags/sd")
      internal static let se = ImageAsset(name: "Flags/se")
      internal static let sg = ImageAsset(name: "Flags/sg")
      internal static let sh = ImageAsset(name: "Flags/sh")
      internal static let si = ImageAsset(name: "Flags/si")
      internal static let sj = ImageAsset(name: "Flags/sj")
      internal static let sk = ImageAsset(name: "Flags/sk")
      internal static let sl = ImageAsset(name: "Flags/sl")
      internal static let sm = ImageAsset(name: "Flags/sm")
      internal static let sn = ImageAsset(name: "Flags/sn")
      internal static let so = ImageAsset(name: "Flags/so")
      internal static let sr = ImageAsset(name: "Flags/sr")
      internal static let ss = ImageAsset(name: "Flags/ss")
      internal static let st = ImageAsset(name: "Flags/st")
      internal static let sv = ImageAsset(name: "Flags/sv")
      internal static let sx = ImageAsset(name: "Flags/sx")
      internal static let sy = ImageAsset(name: "Flags/sy")
      internal static let sz = ImageAsset(name: "Flags/sz")
      internal static let tc = ImageAsset(name: "Flags/tc")
      internal static let td = ImageAsset(name: "Flags/td")
      internal static let tf = ImageAsset(name: "Flags/tf")
      internal static let tg = ImageAsset(name: "Flags/tg")
      internal static let th = ImageAsset(name: "Flags/th")
      internal static let tj = ImageAsset(name: "Flags/tj")
      internal static let tk = ImageAsset(name: "Flags/tk")
      internal static let tl = ImageAsset(name: "Flags/tl")
      internal static let tm = ImageAsset(name: "Flags/tm")
      internal static let tn = ImageAsset(name: "Flags/tn")
      internal static let to = ImageAsset(name: "Flags/to")
      internal static let tr = ImageAsset(name: "Flags/tr")
      internal static let tt = ImageAsset(name: "Flags/tt")
      internal static let tv = ImageAsset(name: "Flags/tv")
      internal static let tw = ImageAsset(name: "Flags/tw")
      internal static let tz = ImageAsset(name: "Flags/tz")
      internal static let ua = ImageAsset(name: "Flags/ua")
      internal static let ug = ImageAsset(name: "Flags/ug")
      internal static let um = ImageAsset(name: "Flags/um")
      internal static let us = ImageAsset(name: "Flags/us")
      internal static let uy = ImageAsset(name: "Flags/uy")
      internal static let uz = ImageAsset(name: "Flags/uz")
      internal static let va = ImageAsset(name: "Flags/va")
      internal static let vc = ImageAsset(name: "Flags/vc")
      internal static let ve = ImageAsset(name: "Flags/ve")
      internal static let vg = ImageAsset(name: "Flags/vg")
      internal static let vi = ImageAsset(name: "Flags/vi")
      internal static let vn = ImageAsset(name: "Flags/vn")
      internal static let vu = ImageAsset(name: "Flags/vu")
      internal static let wf = ImageAsset(name: "Flags/wf")
      internal static let ws = ImageAsset(name: "Flags/ws")
      internal static let xk = ImageAsset(name: "Flags/xk")
      internal static let ye = ImageAsset(name: "Flags/ye")
      internal static let yt = ImageAsset(name: "Flags/yt")
      internal static let za = ImageAsset(name: "Flags/za")
      internal static let zm = ImageAsset(name: "Flags/zm")
      internal static let zw = ImageAsset(name: "Flags/zw")
    }
    internal static let about = ImageAsset(name: "about")
    internal static let appleIcon = ImageAsset(name: "apple_icon")
    internal static let attachmentIcon = ImageAsset(name: "attachment_icon")
    internal static let checkIcon = ImageAsset(name: "check_icon")
    internal static let chevronIcon = ImageAsset(name: "chevron_icon")
    internal static let closeIcon = ImageAsset(name: "close_icon")
    internal static let deleteRow = ImageAsset(name: "delete_row")
    internal static let emailIcon = ImageAsset(name: "email_icon")
    internal static let exitIcon = ImageAsset(name: "exit_icon")
    internal static let eye = ImageAsset(name: "eye")
    internal static let eyeSlash = ImageAsset(name: "eye_slash")
    internal static let googleIcon = ImageAsset(name: "google_icon")
    internal static let lightningIcon = ImageAsset(name: "lightning_icon")
    internal static let linkIcon = ImageAsset(name: "link_icon")
    internal static let location = ImageAsset(name: "location")
    internal static let phoneIcon = ImageAsset(name: "phone_icon")
    internal static let planetIcon = ImageAsset(name: "planet_icon")
    internal static let plusIcon = ImageAsset(name: "plus_icon")
    internal static let qrIcon = ImageAsset(name: "qr_icon")
    internal static let refreshIcon = ImageAsset(name: "refresh_icon")
    internal static let routingIcon = ImageAsset(name: "routing_icon")
    internal static let server = ImageAsset(name: "server")
    internal static let shareIcon = ImageAsset(name: "share_icon")
    internal static let shieldIcon = ImageAsset(name: "shield_icon")
    internal static let statusConnected = ImageAsset(name: "status_connected")
    internal static let statusDisconnected = ImageAsset(name: "status_disconnected")
    internal static let account = ImageAsset(name: "account")
    internal static let delete = ImageAsset(name: "delete")
    internal static let email = ImageAsset(name: "email")
    internal static let faq = ImageAsset(name: "faq")
    internal static let password = ImageAsset(name: "password")
    internal static let settings = ImageAsset(name: "settings")
    internal enum Progress {
      internal static let progress0 = ImageAsset(name: "Progress/Progress=0%")
      internal static let progress10 = ImageAsset(name: "Progress/Progress=10%")
      internal static let progress100 = ImageAsset(name: "Progress/Progress=100%")
      internal static let progress20 = ImageAsset(name: "Progress/Progress=20%")
      internal static let progress30 = ImageAsset(name: "Progress/Progress=30%")
      internal static let progress40 = ImageAsset(name: "Progress/Progress=40%")
      internal static let progress50 = ImageAsset(name: "Progress/Progress=50%")
      internal static let progress60 = ImageAsset(name: "Progress/Progress=60%")
      internal static let progress70 = ImageAsset(name: "Progress/Progress=70%")
      internal static let progress80 = ImageAsset(name: "Progress/Progress=80%")
      internal static let progress90 = ImageAsset(name: "Progress/Progress=90%")
    }
    internal static let network = ImageAsset(name: "network")
    internal static let notifications = ImageAsset(name: "notifications")
    internal static let privacyPolicy = ImageAsset(name: "privacy_policy")
    internal static let routing = ImageAsset(name: "routing")
    internal static let selectServer = ImageAsset(name: "select_server")
    internal static let star = ImageAsset(name: "star")
    internal static let subscriptions = ImageAsset(name: "subscriptions")
    internal static let termsOfService = ImageAsset(name: "terms_of_service")
    internal static let back = ImageAsset(name: "back")
    internal static let backNavigation = ImageAsset(name: "back_navigation")
    internal static let burger = ImageAsset(name: "burger")
    internal static let closeApp = ImageAsset(name: "close_app")
    internal static let disclosure = ImageAsset(name: "disclosure")
    internal static let excludeAll = ImageAsset(name: "exclude_all")
    internal static let launch = ImageAsset(name: "launch")
    internal static let logo = ImageAsset(name: "logo")
    internal static let routingDirection = ImageAsset(name: "routing_direction")
  }
  internal enum TextColor {
    internal static let accentColor = ColorAsset(name: "AccentColor")
    internal static let blueNew = ColorAsset(name: "blueNew")
    internal static let grayDescription = ColorAsset(name: "grayDescription")
    internal static let grayNew = ColorAsset(name: "grayNew")
    internal static let lightTextGray = ColorAsset(name: "lightTextGray")
    internal static let red = ColorAsset(name: "red")
    internal static let textGray = ColorAsset(name: "textGray")
    internal static let textPrimary = ColorAsset(name: "textPrimary")
    internal static let titleBlue = ColorAsset(name: "titleBlue")
    internal static let white = ColorAsset(name: "white")
    internal static let yellowWarning = ColorAsset(name: "yellowWarning")
  }
}
// swiftlint:enable identifier_name line_length nesting type_body_length type_name

// MARK: - Implementation Details

internal final class ColorAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Color = NSColor
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Color = UIColor
  #endif

  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  internal private(set) lazy var color: Color = {
    guard let color = Color(asset: self) else {
      fatalError("Unable to load color asset named \(name).")
    }
    return color
  }()

  #if os(iOS) || os(tvOS)
  @available(iOS 11.0, tvOS 11.0, *)
  internal func color(compatibleWith traitCollection: UITraitCollection) -> Color {
    let bundle = BundleToken.bundle
    guard let color = Color(named: name, in: bundle, compatibleWith: traitCollection) else {
      fatalError("Unable to load color asset named \(name).")
    }
    return color
  }
  #endif

  #if canImport(SwiftUI)
  @available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
  internal private(set) lazy var swiftUIColor: SwiftUI.Color = {
    SwiftUI.Color(asset: self)
  }()
  #endif

  fileprivate init(name: String) {
    self.name = name
  }
}

internal extension ColorAsset.Color {
  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  convenience init?(asset: ColorAsset) {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSColor.Name(asset.name), bundle: bundle)
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

#if canImport(SwiftUI)
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
internal extension SwiftUI.Color {
  init(asset: ColorAsset) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle)
  }
}
#endif

internal struct ImageAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Image = NSImage
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Image = UIImage
  #endif

  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, macOS 10.7, *)
  internal var image: Image {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    let image = Image(named: name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    let name = NSImage.Name(self.name)
    let image = (bundle == .main) ? NSImage(named: name) : bundle.image(forResource: name)
    #elseif os(watchOS)
    let image = Image(named: name)
    #endif
    guard let result = image else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }

  #if os(iOS) || os(tvOS)
  @available(iOS 8.0, tvOS 9.0, *)
  internal func image(compatibleWith traitCollection: UITraitCollection) -> Image {
    let bundle = BundleToken.bundle
    guard let result = Image(named: name, in: bundle, compatibleWith: traitCollection) else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }
  #endif

  #if canImport(SwiftUI)
  @available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
  internal var swiftUIImage: SwiftUI.Image {
    SwiftUI.Image(asset: self)
  }
  #endif
}

internal extension ImageAsset.Image {
  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, *)
  @available(macOS, deprecated,
    message: "This initializer is unsafe on macOS, please use the ImageAsset.image property")
  convenience init?(asset: ImageAsset) {
    #if os(iOS) || os(tvOS)
    let bundle = BundleToken.bundle
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSImage.Name(asset.name))
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

#if canImport(SwiftUI)
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
internal extension SwiftUI.Image {
  init(asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle)
  }

  init(asset: ImageAsset, label: Text) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle, label: label)
  }

  init(decorative asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(decorative: asset.name, bundle: bundle)
  }
}
#endif

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
