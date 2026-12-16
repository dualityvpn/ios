// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum Loc {
  internal enum Account {
    /// Change password
    internal static let changePassword = Loc.tr("Localizable", "Account.Change_Password", fallback: "Change password")
    /// Delete account
    internal static let deleteAccount = Loc.tr("Localizable", "Account.Delete_Account", fallback: "Delete account")
    /// Account has not been verified
    internal static let notVerified = Loc.tr("Localizable", "Account.NotVerified", fallback: "Account has not been verified")
    /// Restore purchases
    internal static let restorePurchases = Loc.tr("Localizable", "Account.Restore_Purchases", fallback: "Restore purchases")
    /// My account
    internal static let title = Loc.tr("Localizable", "Account.Title", fallback: "My account")
    /// Your current password
    internal static let yourCurrentPassword = Loc.tr("Localizable", "Account.Your_Current_Password", fallback: "Your current password")
    /// Your new e-mail
    internal static let yourNewEmail = Loc.tr("Localizable", "Account.Your_New_Email", fallback: "Your new e-mail")
    internal enum DeleteAlert {
      /// Do you really want to delete your account?
      internal static let description = Loc.tr("Localizable", "Account.DeleteAlert.Description", fallback: "Do you really want to delete your account?")
      /// Delete account
      internal static let title = Loc.tr("Localizable", "Account.DeleteAlert.Title", fallback: "Delete account")
    }
    internal enum LogoutAlert {
      /// Log out?
      internal static let title = Loc.tr("Localizable", "Account.LogoutAlert.Title", fallback: "Log out?")
      internal enum Buttons {
        /// Log out
        internal static let logout = Loc.tr("Localizable", "Account.LogoutAlert.Buttons.logout", fallback: "Log out")
      }
    }
    internal enum RestoreAlert {
      /// Purchases restored
      internal static let title = Loc.tr("Localizable", "Account.RestoreAlert.Title", fallback: "Purchases restored")
    }
    internal enum Subscription {
      internal enum Button {
        /// Try Premium
        internal static let premium = Loc.tr("Localizable", "Account.Subscription.Button.Premium", fallback: "Try Premium")
      }
      internal enum Description {
        /// Next reset
        internal static let nextReset = Loc.tr("Localizable", "Account.Subscription.Description.NextReset", fallback: "Next reset")
        /// Package
        internal static let package = Loc.tr("Localizable", "Account.Subscription.Description.Package", fallback: "Package")
        /// Remaining
        internal static let remaining = Loc.tr("Localizable", "Account.Subscription.Description.Remaining", fallback: "Remaining")
        /// Renewal date
        internal static let renewalDate = Loc.tr("Localizable", "Account.Subscription.Description.RenewalDate", fallback: "Renewal date")
        /// Status
        internal static let status = Loc.tr("Localizable", "Account.Subscription.Description.Status", fallback: "Status")
        /// Subscription plan
        internal static let subscriptionPlan = Loc.tr("Localizable", "Account.Subscription.Description.SubscriptionPlan", fallback: "Subscription plan")
      }
      internal enum SubscriptionType {
        /// Basic
        internal static let basic = Loc.tr("Localizable", "Account.Subscription.SubscriptionType.Basic", fallback: "Basic")
        /// Free
        internal static let free = Loc.tr("Localizable", "Account.Subscription.SubscriptionType.Free", fallback: "Free")
      }
    }
  }
  internal enum Biometric {
    internal enum ButtonTitle {
      /// Log out completely
      internal static let logout = Loc.tr("Localizable", "Biometric.buttonTitle.logout", fallback: "Log out completely")
    }
  }
  internal enum ChangeEmail {
    /// Change e-mail
    internal static let title = Loc.tr("Localizable", "ChangeEmail.Title", fallback: "Change e-mail")
    internal enum Alert {
      internal enum EmailHadChanged {
        /// Your e-mail address has been changed
        internal static let title = Loc.tr("Localizable", "ChangeEmail.Alert.EmailHadChanged.title", fallback: "Your e-mail address has been changed")
      }
    }
  }
  internal enum ChangeLanguage {
    /// Arabic
    internal static let arabic = Loc.tr("Localizable", "ChangeLanguage.Arabic", fallback: "Arabic")
    /// Armenian
    internal static let armenian = Loc.tr("Localizable", "ChangeLanguage.Armenian", fallback: "Armenian")
    /// English
    internal static let english = Loc.tr("Localizable", "ChangeLanguage.English", fallback: "English")
    /// French
    internal static let french = Loc.tr("Localizable", "ChangeLanguage.French", fallback: "French")
    /// German
    internal static let german = Loc.tr("Localizable", "ChangeLanguage.German", fallback: "German")
    /// Greek
    internal static let greek = Loc.tr("Localizable", "ChangeLanguage.Greek", fallback: "Greek")
    /// Hindi
    internal static let hindi = Loc.tr("Localizable", "ChangeLanguage.Hindi", fallback: "Hindi")
    /// Indonesian
    internal static let indonesian = Loc.tr("Localizable", "ChangeLanguage.Indonesian", fallback: "Indonesian")
    /// Italian
    internal static let italian = Loc.tr("Localizable", "ChangeLanguage.Italian", fallback: "Italian")
    /// Japanese
    internal static let japanese = Loc.tr("Localizable", "ChangeLanguage.Japanese", fallback: "Japanese")
    /// Kazakh
    internal static let kazakh = Loc.tr("Localizable", "ChangeLanguage.Kazakh", fallback: "Kazakh")
    /// Kyrgyz
    internal static let kyrgyz = Loc.tr("Localizable", "ChangeLanguage.Kyrgyz", fallback: "Kyrgyz")
    /// Polish
    internal static let polish = Loc.tr("Localizable", "ChangeLanguage.Polish", fallback: "Polish")
    /// Portuguese
    internal static let portuguese = Loc.tr("Localizable", "ChangeLanguage.Portuguese", fallback: "Portuguese")
    /// Romanian
    internal static let romanian = Loc.tr("Localizable", "ChangeLanguage.Romanian", fallback: "Romanian")
    /// Russian
    internal static let russian = Loc.tr("Localizable", "ChangeLanguage.Russian", fallback: "Russian")
    /// Spanish
    internal static let spanish = Loc.tr("Localizable", "ChangeLanguage.Spanish", fallback: "Spanish")
    /// Language
    internal static let title = Loc.tr("Localizable", "ChangeLanguage.Title", fallback: "Language")
    /// Turkish
    internal static let turkish = Loc.tr("Localizable", "ChangeLanguage.Turkish", fallback: "Turkish")
    /// Ukrainian
    internal static let ukrainian = Loc.tr("Localizable", "ChangeLanguage.Ukrainian", fallback: "Ukrainian")
    /// Uzbek
    internal static let uzbek = Loc.tr("Localizable", "ChangeLanguage.Uzbek", fallback: "Uzbek")
    /// Vietnamese
    internal static let vietnamese = Loc.tr("Localizable", "ChangeLanguage.Vietnamese", fallback: "Vietnamese")
    internal enum RestartRequired {
      /// To switch to %@, the app needs to restart. Restart now?
      internal static func message(_ p1: Any) -> String {
        return Loc.tr("Localizable", "ChangeLanguage.RestartRequired.Message", String(describing: p1), fallback: "To switch to %@, the app needs to restart. Restart now?")
      }
      /// Restart now
      internal static let restartNow = Loc.tr("Localizable", "ChangeLanguage.RestartRequired.RestartNow", fallback: "Restart now")
      /// Restart required
      internal static let title = Loc.tr("Localizable", "ChangeLanguage.RestartRequired.Title", fallback: "Restart required")
    }
  }
  internal enum ChangePassword {
    /// New password
    internal static let newPassword = Loc.tr("Localizable", "ChangePassword.NewPassword", fallback: "New password")
    /// Repeat new password
    internal static let repeatPassword = Loc.tr("Localizable", "ChangePassword.RepeatPassword", fallback: "Repeat new password")
    /// Change password
    internal static let title = Loc.tr("Localizable", "ChangePassword.Title", fallback: "Change password")
    internal enum Alert {
      internal enum PasswordHadChanged {
        /// Your password has been changed
        internal static let title = Loc.tr("Localizable", "ChangePassword.Alert.PasswordHadChanged.title", fallback: "Your password has been changed")
      }
    }
  }
  internal enum ClientVersion {
    internal enum Alert {
      /// Your app version is outdated.
      /// Please update.
      internal static let title = Loc.tr("Localizable", "ClientVersion.alert.title", fallback: "Your app version is outdated.\nPlease update.")
    }
  }
  internal enum Code {
    /// A voucher key, a friend’s referral code or a promo code: type it as you got it.
    internal static let description = Loc.tr("Localizable", "Code.Description", fallback: "A voucher key, a friend’s referral code or a promo code: type it as you got it.")
    /// Your code
    internal static let placeholder = Loc.tr("Localizable", "Code.Placeholder", fallback: "Your code")
    /// Redeem
    internal static let redeem = Loc.tr("Localizable", "Code.Redeem", fallback: "Redeem")
    /// Enter a code
    internal static let title = Loc.tr("Localizable", "Code.Title", fallback: "Enter a code")
    internal enum Error {
      /// You already have an active subscription. Keep the code: you can redeem it once your current subscription ends.
      internal static let activeSubscription = Loc.tr("Localizable", "Code.Error.ActiveSubscription", fallback: "You already have an active subscription. Keep the code: you can redeem it once your current subscription ends.")
      /// This code has already been redeemed.
      internal static let alreadyRedeemed = Loc.tr("Localizable", "Code.Error.AlreadyRedeemed", fallback: "This code has already been redeemed.")
      /// Your account has already received this bonus.
      internal static let alreadyUsed = Loc.tr("Localizable", "Code.Error.AlreadyUsed", fallback: "Your account has already received this bonus.")
      /// This code has expired or has no uses left.
      internal static let expired = Loc.tr("Localizable", "Code.Error.Expired", fallback: "This code has expired or has no uses left.")
      /// We couldn’t find this code. Check it and try again.
      internal static let notFound = Loc.tr("Localizable", "Code.Error.NotFound", fallback: "We couldn’t find this code. Check it and try again.")
      /// This is your own referral code. Share it with friends instead.
      internal static let ownCode = Loc.tr("Localizable", "Code.Error.OwnCode", fallback: "This is your own referral code. Share it with friends instead.")
      /// Too many attempts. Try again later.
      internal static let tooManyAttempts = Loc.tr("Localizable", "Code.Error.TooManyAttempts", fallback: "Too many attempts. Try again later.")
      /// This code can’t be redeemed right now. It’s still valid: contact support and we’ll help.
      internal static let unavailable = Loc.tr("Localizable", "Code.Error.Unavailable", fallback: "This code can’t be redeemed right now. It’s still valid: contact support and we’ll help.")
      /// Your plan already has unlimited traffic, so this code has nothing to add.
      internal static let unlimitedTraffic = Loc.tr("Localizable", "Code.Error.UnlimitedTraffic", fallback: "Your plan already has unlimited traffic, so this code has nothing to add.")
    }
    internal enum Referral {
      /// Code applied. Bonus traffic has been added to your account.
      internal static let applied = Loc.tr("Localizable", "Code.Referral.Applied", fallback: "Code applied. Bonus traffic has been added to your account.")
    }
    internal enum Voucher {
      /// Answer to a redeemed voucher key. %1$@ = the plan's name (Common.Premium or Account.Subscription.SubscriptionType.Basic), %2$@ = the access_until date, formatted by the app.
      internal static func redeemed(_ p1: Any, _ p2: Any) -> String {
        return Loc.tr("Localizable", "Code.Voucher.Redeemed", String(describing: p1), String(describing: p2), fallback: "Code redeemed: %1$@ until %2$@.")
      }
    }
  }
  internal enum Common {
    /// Apple
    internal static let apple = Loc.tr("Localizable", "Common.Apple", fallback: "Apple")
    /// Cancel
    internal static let cancel = Loc.tr("Localizable", "Common.Cancel", fallback: "Cancel")
    /// Connected
    internal static let connected = Loc.tr("Localizable", "Common.Connected", fallback: "Connected")
    /// Continue
    internal static let `continue` = Loc.tr("Localizable", "Common.Continue", fallback: "Continue")
    /// Decline
    internal static let decline = Loc.tr("Localizable", "Common.Decline", fallback: "Decline")
    /// Delete
    internal static let delete = Loc.tr("Localizable", "Common.Delete", fallback: "Delete")
    /// Disconnected
    internal static let disconnected = Loc.tr("Localizable", "Common.Disconnected", fallback: "Disconnected")
    /// Done
    internal static let done = Loc.tr("Localizable", "Common.Done", fallback: "Done")
    /// E-mail
    internal static let email = Loc.tr("Localizable", "Common.Email", fallback: "E-mail")
    /// GB
    internal static let gb = Loc.tr("Localizable", "Common.GB", fallback: "GB")
    /// Google
    internal static let google = Loc.tr("Localizable", "Common.Google", fallback: "Google")
    /// MB
    internal static let mb = Loc.tr("Localizable", "Common.MB", fallback: "MB")
    /// Premium
    internal static let premium = Loc.tr("Localizable", "Common.Premium", fallback: "Premium")
    /// Retry
    internal static let retry = Loc.tr("Localizable", "Common.Retry", fallback: "Retry")
    /// Update
    internal static let update = Loc.tr("Localizable", "Common.Update", fallback: "Update")
  }
  internal enum CustomRouting {
    /// All countries
    internal static let allcountry = Loc.tr("Localizable", "CustomRouting.allcountry", fallback: "All countries")
    /// Rule
    internal static let rule = Loc.tr("Localizable", "CustomRouting.rule", fallback: "Rule")
    /// Select the country
    internal static let selectedCountry = Loc.tr("Localizable", "CustomRouting.selectedCountry", fallback: "Select the country")
    /// Select the server
    internal static let selectedServer = Loc.tr("Localizable", "CustomRouting.selectedServer", fallback: "Select the server")
    /// Rule creation
    internal static let title = Loc.tr("Localizable", "CustomRouting.title", fallback: "Rule creation")
    internal enum FirstStep {
      /// We recommend filling in the fields step by step when creating a rule — start with the name and main server, then continue sequentially
      internal static let description = Loc.tr("Localizable", "CustomRouting.FirstStep.Description", fallback: "We recommend filling in the fields step by step when creating a rule — start with the name and main server, then continue sequentially")
      /// Step by step
      internal static let title = Loc.tr("Localizable", "CustomRouting.FirstStep.Title", fallback: "Step by step")
    }
    internal enum AddAnotherButton {
      /// Add another one
      internal static let title = Loc.tr("Localizable", "CustomRouting.addAnotherButton.title", fallback: "Add another one")
    }
    internal enum Bypass {
      /// Select countries that should not be routed through the VPN
      internal static let description = Loc.tr("Localizable", "CustomRouting.bypass.description", fallback: "Select countries that should not be routed through the VPN")
      /// Bypass
      internal static let title = Loc.tr("Localizable", "CustomRouting.bypass.title", fallback: "Bypass")
    }
    internal enum CreateButton {
      /// Create
      internal static let title = Loc.tr("Localizable", "CustomRouting.createButton.title", fallback: "Create")
    }
    internal enum Direction {
      /// Using the «Direction» feature, you can select specific countries and servers for their routing
      internal static let description = Loc.tr("Localizable", "CustomRouting.direction.description", fallback: "Using the «Direction» feature, you can select specific countries and servers for their routing")
      /// Direction
      internal static let title = Loc.tr("Localizable", "CustomRouting.direction.title", fallback: "Direction")
      internal enum Toast {
        /// Create your own geo rules: choose a country and the server its traffic goes through
        internal static let description = Loc.tr("Localizable", "CustomRouting.direction.toast.description", fallback: "Create your own geo rules: choose a country and the server its traffic goes through")
      }
    }
    internal enum Exclusion {
      internal enum Toast {
        /// Using the «Bypass» feature, you can select countries whose traffic will bypass the VPN and go directly
        internal static let description = Loc.tr("Localizable", "CustomRouting.exclusion.toast.description", fallback: "Using the «Bypass» feature, you can select countries whose traffic will bypass the VPN and go directly")
      }
    }
    internal enum MainServer {
      /// Select default gateway server
      internal static let description = Loc.tr("Localizable", "CustomRouting.mainServer.description", fallback: "Select default gateway server")
      /// Main server
      internal static let title = Loc.tr("Localizable", "CustomRouting.mainServer.title", fallback: "Main server")
      internal enum ExcludeAll {
        /// Exclude all
        internal static let title = Loc.tr("Localizable", "CustomRouting.mainServer.excludeAll.title", fallback: "Exclude all")
      }
      internal enum Toast {
        /// Your default server choice determines the primary connection for data transfers.
        internal static let description = Loc.tr("Localizable", "CustomRouting.mainServer.toast.description", fallback: "Your default server choice determines the primary connection for data transfers.")
      }
    }
    internal enum Name {
      /// Enter rule name
      internal static let placeholder = Loc.tr("Localizable", "CustomRouting.name.placeholder", fallback: "Enter rule name")
      /// Name
      internal static let title = Loc.tr("Localizable", "CustomRouting.name.title", fallback: "Name")
    }
    internal enum SaveButton {
      /// Save changes
      internal static let title = Loc.tr("Localizable", "CustomRouting.saveButton.title", fallback: "Save changes")
    }
    internal enum Settings {
      /// Settings
      internal static let button = Loc.tr("Localizable", "CustomRouting.settings.Button", fallback: "Settings")
    }
  }
  internal enum Dashboard {
    internal enum ButtonTitle {
      /// Change
      internal static let change = Loc.tr("Localizable", "Dashboard.ButtonTitle.Change", fallback: "Change")
      /// Connect
      internal static let connect = Loc.tr("Localizable", "Dashboard.ButtonTitle.Connect", fallback: "Connect")
      /// Connecting
      internal static let connecting = Loc.tr("Localizable", "Dashboard.ButtonTitle.Connecting", fallback: "Connecting")
      /// Disconnect
      internal static let disconnect = Loc.tr("Localizable", "Dashboard.ButtonTitle.Disconnect", fallback: "Disconnect")
      /// Disconnecting
      internal static let disconnecting = Loc.tr("Localizable", "Dashboard.ButtonTitle.Disconnecting", fallback: "Disconnecting")
      /// Settings for the current rule
      internal static let settings = Loc.tr("Localizable", "Dashboard.ButtonTitle.Settings", fallback: "Settings for the current rule")
      /// Try it now
      internal static let tryItNow = Loc.tr("Localizable", "Dashboard.ButtonTitle.TryItNow", fallback: "Try it now")
    }
    internal enum ConnectedInformation {
      /// Mb/s
      internal static let mbs = Loc.tr("Localizable", "Dashboard.ConnectedInformation.MBS", fallback: "Mb/s")
      /// ms
      internal static let ms = Loc.tr("Localizable", "Dashboard.ConnectedInformation.Ms", fallback: "ms")
      /// Ping
      internal static let ping = Loc.tr("Localizable", "Dashboard.ConnectedInformation.Ping", fallback: "Ping")
      /// Native ICU string; the app fills the placeholders at runtime.
      internal static let pingMs = Loc.tr("Localizable", "Dashboard.ConnectedInformation.PingMs", fallback: "{ping} ms")
      /// Speed
      internal static let speed = Loc.tr("Localizable", "Dashboard.ConnectedInformation.Speed", fallback: "Speed")
      /// Native ICU string; the app fills the placeholders at runtime.
      internal static let speedKbps = Loc.tr("Localizable", "Dashboard.ConnectedInformation.SpeedKbps", fallback: "{speed} Kb/s")
    }
    internal enum LimitExhausted {
      /// You’ve used your free traffic. It renews at the next reset, or get Premium for no traffic limit.
      internal static let description = Loc.tr("Localizable", "Dashboard.LimitExhausted.Description", fallback: "You’ve used your free traffic. It renews at the next reset, or get Premium for no traffic limit.")
      /// Traffic limit reached
      internal static let title = Loc.tr("Localizable", "Dashboard.LimitExhausted.Title", fallback: "Traffic limit reached")
      internal enum Button {
        /// Upgrade now
        internal static let title = Loc.tr("Localizable", "Dashboard.LimitExhausted.Button.Title", fallback: "Upgrade now")
      }
      internal enum Invite {
        /// Invite a friend
        internal static let button = Loc.tr("Localizable", "Dashboard.LimitExhausted.Invite.Button", fallback: "Invite a friend")
        /// Your friend gets it right away. You get one when they subscribe.
        internal static let description = Loc.tr("Localizable", "Dashboard.LimitExhausted.Invite.Description", fallback: "Your friend gets it right away. You get one when they subscribe.")
        /// A month of Premium for a friend
        internal static let title = Loc.tr("Localizable", "Dashboard.LimitExhausted.Invite.Title", fallback: "A month of Premium for a friend")
      }
    }
    internal enum Traffic {
      /// Available
      internal static let available = Loc.tr("Localizable", "Dashboard.Traffic.Available", fallback: "Available")
      /// Next reset in
      internal static let nextReset = Loc.tr("Localizable", "Dashboard.Traffic.NextReset", fallback: "Next reset in")
      /// Native ICU string; the app fills the placeholders at runtime.
      internal static let nextResetInDays = Loc.tr("Localizable", "Dashboard.Traffic.NextResetInDays", fallback: "Next reset in {count} {count, plural, one {day} other {days}}")
      /// Native ICU string; the app fills the placeholders at runtime.
      internal static let nextResetInHours = Loc.tr("Localizable", "Dashboard.Traffic.NextResetInHours", fallback: "Next reset in {count} {count, plural, one {hour} other {hours}}")
      /// Used
      internal static let used = Loc.tr("Localizable", "Dashboard.Traffic.Used", fallback: "Used")
      internal enum NextReset {
        /// Days
        internal static let days = Loc.tr("Localizable", "Dashboard.Traffic.NextReset.Days", fallback: "Days")
        /// Next reset today
        internal static let today = Loc.tr("Localizable", "Dashboard.Traffic.NextReset.Today", fallback: "Next reset today")
      }
    }
    internal enum Welcome {
      /// Welcome to Duality VPN
      internal static let title = Loc.tr("Localizable", "Dashboard.Welcome.Title", fallback: "Welcome to Duality VPN")
    }
  }
  internal enum Debug {
    /// App version
    internal static let appVersion = Loc.tr("Localizable", "Debug.appVersion", fallback: "App version")
    /// Build number
    internal static let buildNumber = Loc.tr("Localizable", "Debug.buildNumber", fallback: "Build number")
  }
  internal enum Errors {
    /// Object not found in secure storage
    internal static let emptySecureStorage = Loc.tr("Localizable", "Errors.EmptySecureStorage", fallback: "Object not found in secure storage")
    /// No available servers were found
    internal static let emptyServerList = Loc.tr("Localizable", "Errors.EmptyServerList", fallback: "No available servers were found")
    /// No VPN privacy policy
    internal static let noVpnPrivacyPolicy = Loc.tr("Localizable", "Errors.NoVpnPrivacyPolicy", fallback: "No VPN privacy policy")
    /// VPN traffic is not available
    internal static let trafficNotAvailable = Loc.tr("Localizable", "Errors.TrafficNotAvailable", fallback: "VPN traffic is not available")
  }
  internal enum Fields {
    internal enum Email {
      /// Your e-mail
      internal static let title = Loc.tr("Localizable", "Fields.Email.Title", fallback: "Your e-mail")
    }
    internal enum Password {
      /// Your password
      internal static let title = Loc.tr("Localizable", "Fields.Password.Title", fallback: "Your password")
    }
    internal enum PasswordConfirm {
      /// Repeat your password
      internal static let title = Loc.tr("Localizable", "Fields.Password_Confirm.Title", fallback: "Repeat your password")
    }
  }
  internal enum FieldsErrors {
    internal enum Email {
      /// Please enter your e-mail address
      internal static let isEmpty = Loc.tr("Localizable", "FieldsErrors.Email.IsEmpty", fallback: "Please enter your e-mail address")
      /// Please enter a valid e-mail address
      internal static let regexFailed = Loc.tr("Localizable", "FieldsErrors.Email.RegexFailed", fallback: "Please enter a valid e-mail address")
    }
    internal enum Password {
      /// Please enter your password
      internal static let isEmpty = Loc.tr("Localizable", "FieldsErrors.Password.IsEmpty", fallback: "Please enter your password")
      /// Passwords do not match. Please re-enter
      internal static let passwordsDontMatch = Loc.tr("Localizable", "FieldsErrors.Password.PasswordsDontMatch", fallback: "Passwords do not match. Please re-enter")
      /// Password is too long
      internal static let tooLong = Loc.tr("Localizable", "FieldsErrors.Password.TooLong", fallback: "Password is too long")
      /// Password must be at least 8 characters long
      internal static let tooLowPrivacy = Loc.tr("Localizable", "FieldsErrors.Password.TooLowPrivacy", fallback: "Password must be at least 8 characters long")
    }
  }
  internal enum Menu {
    /// Exit
    internal static let exit = Loc.tr("Localizable", "Menu.exit", fallback: "Exit")
  }
  internal enum Navigation {
    /// Back
    internal static let back = Loc.tr("Localizable", "Navigation.Back", fallback: "Back")
  }
  internal enum Network {
    /// Network
    internal static let title = Loc.tr("Localizable", "Network.title", fallback: "Network")
    internal enum CustomRouting {
      /// Choose which traffic goes through the VPN
      internal static let description = Loc.tr("Localizable", "Network.CustomRouting.Description", fallback: "Choose which traffic goes through the VPN")
      /// Custom routing
      internal static let title = Loc.tr("Localizable", "Network.CustomRouting.Title", fallback: "Custom routing")
    }
    internal enum Routing {
      /// When this is on, traffic to sites and services in your current country does not go through the VPN. Local services open faster, and traffic to other countries still goes through the VPN.
      internal static let description = Loc.tr("Localizable", "Network.Routing.Description", fallback: "When this is on, traffic to sites and services in your current country does not go through the VPN. Local services open faster, and traffic to other countries still goes through the VPN.")
      /// Don’t use the VPN for traffic within my current country
      internal static let title = Loc.tr("Localizable", "Network.Routing.Title", fallback: "Don’t use the VPN for traffic within my current country")
    }
  }
  internal enum NetworkError {
    /// Incorrect server response
    internal static let invalidResponse = Loc.tr("Localizable", "NetworkError.invalidResponse", fallback: "Incorrect server response")
    /// No internet connection.
    internal static let noInternet = Loc.tr("Localizable", "NetworkError.noInternet", fallback: "No internet connection.")
    /// Server connection error. Please disconnect the VPN
    internal static let sslError = Loc.tr("Localizable", "NetworkError.sslError", fallback: "Server connection error. Please disconnect the VPN")
    /// The request took too long to complete. Please check your internet connection and try again
    internal static let timeout = Loc.tr("Localizable", "NetworkError.timeout", fallback: "The request took too long to complete. Please check your internet connection and try again")
    /// Connection error
    internal static let title = Loc.tr("Localizable", "NetworkError.Title", fallback: "Connection error")
    /// This is only available to signed-in users
    internal static let unauthorized = Loc.tr("Localizable", "NetworkError.unauthorized", fallback: "This is only available to signed-in users")
    /// Something went wrong
    internal static let unknown = Loc.tr("Localizable", "NetworkError.unknown", fallback: "Something went wrong")
  }
  internal enum Notification {
    /// Duality VPN
    internal static let title = Loc.tr("Localizable", "Notification.Title", fallback: "Duality VPN")
    internal enum Message {
      /// Please select a server
      internal static let serverNoSelected = Loc.tr("Localizable", "Notification.Message.Server_no_selected", fallback: "Please select a server")
    }
    internal enum Recommendation {
      /// We strongly recommend that you enable notifications because:
      internal static let title = Loc.tr("Localizable", "Notification.Recommendation.Title", fallback: "We strongly recommend that you enable notifications because:")
    }
    internal enum Switch {
      /// Get timely updates about your traffic usage, connection status, and important security alerts.
      internal static let description = Loc.tr("Localizable", "Notification.Switch.Description", fallback: "Get timely updates about your traffic usage, connection status, and important security alerts.")
      /// Stay informed about your
      /// traffic status
      internal static let title = Loc.tr("Localizable", "Notification.Switch.Title", fallback: "Stay informed about your\ntraffic status")
    }
  }
  internal enum Paywall {
    /// Privacy Policy
    internal static let privacy = Loc.tr("Localizable", "Paywall.Privacy", fallback: "Privacy Policy")
    /// Renews automatically. Cancel anytime in Settings.
    internal static let renewal = Loc.tr("Localizable", "Paywall.Renewal", fallback: "Renews automatically. Cancel anytime in Settings.")
    /// Restore purchases
    internal static let restore = Loc.tr("Localizable", "Paywall.Restore", fallback: "Restore purchases")
    /// Choose a plan. Cancel anytime.
    internal static let subtitle = Loc.tr("Localizable", "Paywall.Subtitle", fallback: "Choose a plan. Cancel anytime.")
    /// Terms of Service
    internal static let terms = Loc.tr("Localizable", "Paywall.Terms", fallback: "Terms of Service")
    internal enum Cta {
      /// Subscribe
      internal static let subscribe = Loc.tr("Localizable", "Paywall.CTA.Subscribe", fallback: "Subscribe")
      /// Start free trial
      internal static let trial = Loc.tr("Localizable", "Paywall.CTA.Trial", fallback: "Start free trial")
    }
    internal enum Feature {
      /// Servers around the world
      internal static let _1 = Loc.tr("Localizable", "Paywall.Feature.1", fallback: "Servers around the world")
      /// No traffic limit
      internal static let _2 = Loc.tr("Localizable", "Paywall.Feature.2", fallback: "No traffic limit")
      /// %1$@ = maxDevices from plans.premium (marketing metadata, not backend-enforced).
      internal static func _3(_ p1: Any) -> String {
        return Loc.tr("Localizable", "Paywall.Feature.3", String(describing: p1), fallback: "Up to %1$@ devices")
      }
      /// Smart routing by country
      internal static let _4 = Loc.tr("Localizable", "Paywall.Feature.4", fallback: "Smart routing by country")
    }
    internal enum Onboarding {
      /// Get Duality Premium
      internal static let title = Loc.tr("Localizable", "Paywall.Onboarding.Title", fallback: "Get Duality Premium")
    }
    internal enum Plan {
      /// Monthly
      internal static let monthly = Loc.tr("Localizable", "Paywall.Plan.Monthly", fallback: "Monthly")
      /// per month
      internal static let perMonth = Loc.tr("Localizable", "Paywall.Plan.PerMonth", fallback: "per month")
      /// per year
      internal static let perYear = Loc.tr("Localizable", "Paywall.Plan.PerYear", fallback: "per year")
      /// Badge on the yearly plan. %1$@ = the saving against twelve monthly payments, formatted by the app (e.g. 45%).
      internal static func save(_ p1: Any) -> String {
        return Loc.tr("Localizable", "Paywall.Plan.Save", String(describing: p1), fallback: "Save %1$@")
      }
      /// Yearly
      internal static let yearly = Loc.tr("Localizable", "Paywall.Plan.Yearly", fallback: "Yearly")
    }
    internal enum TrafficOut {
      /// You've used your free traffic
      internal static let title = Loc.tr("Localizable", "Paywall.TrafficOut.Title", fallback: "You've used your free traffic")
    }
    internal enum Trial {
      /// %1$@ = trial length from the store offer (e.g. 7 days), %2$@ = billed price of the product, %3$@ = Paywall.Plan.PerYear or Paywall.Plan.PerMonth. Empty when the product has no trial in this store.
      internal static func line(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
        return Loc.tr("Localizable", "Paywall.Trial.Line", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@ free, then %2$@ %3$@")
      }
    }
  }
  internal enum PaywallBuilder {
    internal enum Cta {
      /// Purchase button of the Adapty paywall when the selected plan has a free trial. %1$@ = trial length in days, from products.json (the paywall's plans share one length). The wording holds for 5 to 20 days in every locale.
      internal static func trial(_ p1: Any) -> String {
        return Loc.tr("Localizable", "PaywallBuilder.CTA.Trial", String(describing: p1), fallback: "Start %1$@-day free trial")
      }
    }
  }
  internal enum PolicyAcceptance {
    internal enum Button {
      /// Accept
      internal static let accept = Loc.tr("Localizable", "PolicyAcceptance.Button.accept", fallback: "Accept")
    }
    internal enum Error {
      /// You need to accept all policies to continue using the service.
      internal static let description = Loc.tr("Localizable", "PolicyAcceptance.Error.description", fallback: "You need to accept all policies to continue using the service.")
      /// Policies not accepted
      internal static let title = Loc.tr("Localizable", "PolicyAcceptance.Error.title", fallback: "Policies not accepted")
    }
    internal enum Success {
      /// Thank you for accepting our policies. You can now continue using the service.
      internal static let subtitle = Loc.tr("Localizable", "PolicyAcceptance.Success.subtitle", fallback: "Thank you for accepting our policies. You can now continue using the service.")
      /// All policies accepted
      internal static let title = Loc.tr("Localizable", "PolicyAcceptance.Success.title", fallback: "All policies accepted")
    }
    internal enum Vpn {
      /// Accept the VPN privacy policy
      internal static let title = Loc.tr("Localizable", "PolicyAcceptance.Vpn.Title", fallback: "Accept the VPN privacy policy")
    }
  }
  internal enum RecoverAccount {
    /// Enter your e-mail address and we’ll send you a link to reset your password
    internal static let prompt = Loc.tr("Localizable", "RecoverAccount.Prompt", fallback: "Enter your e-mail address and we’ll send you a link to reset your password")
    /// Reset password
    internal static let titleButton = Loc.tr("Localizable", "RecoverAccount.TitleButton", fallback: "Reset password")
    /// Reset password
    internal static let welcome = Loc.tr("Localizable", "RecoverAccount.Welcome", fallback: "Reset password")
    internal enum Resend {
      /// Resend e-mail
      internal static let button = Loc.tr("Localizable", "RecoverAccount.Resend.Button", fallback: "Resend e-mail")
      /// Didn’t get the e-mail?
      internal static let prompt = Loc.tr("Localizable", "RecoverAccount.Resend.Prompt", fallback: "Didn’t get the e-mail?")
    }
    internal enum Success {
      /// We will send you a link where you can change your password.
      internal static let title = Loc.tr("Localizable", "RecoverAccount.Success.Title", fallback: "We will send you a link where you can change your password.")
    }
  }
  internal enum Referral {
    /// Claim
    internal static let claim = Loc.tr("Localizable", "Referral.Claim", fallback: "Claim")
    /// Your friend gets the free month once per device.
    internal static let rules = Loc.tr("Localizable", "Referral.Rules", fallback: "Your friend gets the free month once per device.")
    /// Your friend gets a month of Premium after their first connection. You get a month when they subscribe.
    internal static let subtitle = Loc.tr("Localizable", "Referral.Subtitle", fallback: "Your friend gets a month of Premium after their first connection. You get a month when they subscribe.")
    /// Refer a friend
    internal static let title = Loc.tr("Localizable", "Referral.Title", fallback: "Refer a friend")
    internal enum Free {
      /// %1$@ = referral reward GB from plans.referral.rewardGb (15).
      internal static func gb(_ p1: Any) -> String {
        return Loc.tr("Localizable", "Referral.Free.GB", String(describing: p1), fallback: "Free %1$@ GB")
      }
      /// A month of Premium
      internal static let month = Loc.tr("Localizable", "Referral.Free.Month", fallback: "A month of Premium")
      /// Invite a friend and get
      internal static let title = Loc.tr("Localizable", "Referral.Free.Title", fallback: "Invite a friend and get")
    }
    internal enum Invited {
      /// No invited friends yet
      internal static let empty = Loc.tr("Localizable", "Referral.Invited.Empty", fallback: "No invited friends yet")
      /// You invited
      internal static let title = Loc.tr("Localizable", "Referral.Invited.Title", fallback: "You invited")
    }
    internal enum Qr {
      /// Scan to refer a friend
      internal static let description = Loc.tr("Localizable", "Referral.QR.Description", fallback: "Scan to refer a friend")
      /// Failed to generate QR code
      internal static let generationFailed = Loc.tr("Localizable", "Referral.QR.GenerationFailed", fallback: "Failed to generate QR code")
      /// Link copied
      internal static let linkCopied = Loc.tr("Localizable", "Referral.QR.LinkCopied", fallback: "Link copied")
      /// Your referral link
      internal static let referralLink = Loc.tr("Localizable", "Referral.QR.ReferralLink", fallback: "Your referral link")
      /// Share
      internal static let share = Loc.tr("Localizable", "Referral.QR.Share", fallback: "Share")
      /// Share QR code
      internal static let title = Loc.tr("Localizable", "Referral.QR.Title", fallback: "Share QR code")
      /// QR code unavailable
      internal static let unavailable = Loc.tr("Localizable", "Referral.QR.Unavailable", fallback: "QR code unavailable")
    }
    internal enum Share {
      /// Invitation to Duality VPN
      internal static let invitationTitle = Loc.tr("Localizable", "Referral.Share.InvitationTitle", fallback: "Invitation to Duality VPN")
      /// Share link
      internal static let shareLink = Loc.tr("Localizable", "Referral.Share.ShareLink", fallback: "Share link")
      /// Share QR
      internal static let shareQR = Loc.tr("Localizable", "Referral.Share.ShareQR", fallback: "Share QR")
      /// Try Duality VPN
      internal static let subject = Loc.tr("Localizable", "Referral.Share.Subject", fallback: "Try Duality VPN")
      /// Links to share
      internal static let title = Loc.tr("Localizable", "Referral.Share.Title", fallback: "Links to share")
    }
    internal enum Steps {
      /// They connect and get a month of Premium
      internal static let connect = Loc.tr("Localizable", "Referral.Steps.Connect", fallback: "They connect and get a month of Premium")
      /// Send your friend the link or QR code
      internal static let link = Loc.tr("Localizable", "Referral.Steps.Link", fallback: "Send your friend the link or QR code")
      /// When they subscribe, you get a month of Premium
      internal static let subscribe = Loc.tr("Localizable", "Referral.Steps.Subscribe", fallback: "When they subscribe, you get a month of Premium")
    }
  }
  internal enum Router {
    /// You set up the router from a computer. Send yourself the link and open it there.
    internal static let computer = Loc.tr("Localizable", "Router.Computer", fallback: "You set up the router from a computer. Send yourself the link and open it there.")
    /// Set up the VPN on your router once, and every device at home goes through it, including TVs and game consoles.
    internal static let description = Loc.tr("Localizable", "Router.Description", fallback: "Set up the VPN on your router once, and every device at home goes through it, including TVs and game consoles.")
    /// Open the guide
    internal static let openGuide = Loc.tr("Localizable", "Router.OpenGuide", fallback: "Open the guide")
    /// Send the link to myself
    internal static let sendLink = Loc.tr("Localizable", "Router.SendLink", fallback: "Send the link to myself")
    /// For now, this works with routers running OpenWrt.
    internal static let supported = Loc.tr("Localizable", "Router.Supported", fallback: "For now, this works with routers running OpenWrt.")
    /// Set up a router
    internal static let title = Loc.tr("Localizable", "Router.Title", fallback: "Set up a router")
  }
  internal enum Routing {
    /// The list is empty
    internal static let emptyList = Loc.tr("Localizable", "Routing.EmptyList", fallback: "The list is empty")
    /// Unnamed rule
    internal static let unnamedRule = Loc.tr("Localizable", "Routing.UnnamedRule", fallback: "Unnamed rule")
    internal enum CustomRouting {
      /// Create new
      internal static let createNewRule = Loc.tr("Localizable", "Routing.Custom_Routing.create_new_rule", fallback: "Create new")
      internal enum TailorVPN {
        internal enum Gift {
          /// If you turn on notifications now
          internal static let description = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Gift.description", fallback: "If you turn on notifications now")
          /// %1$@ = free welcome gift GB from plans.free.welcomeGb (1).
          internal static func title(_ p1: Any) -> String {
            return Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Gift.title", String(describing: p1), fallback: "%1$@ GB as a gift")
          }
        }
        internal enum Instantly {
          /// If the VPN suddenly disconnects, you will receive an immediate notification
          internal static let description = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Instantly.description", fallback: "If the VPN suddenly disconnects, you will receive an immediate notification")
          /// Know about failures instantly
          internal static let title = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Instantly.title", fallback: "Know about failures instantly")
        }
        internal enum MonitorTraffic {
          /// You will always know how much traffic is left
          internal static let description = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Monitor_traffic.description", fallback: "You will always know how much traffic is left")
          /// Monitor traffic
          internal static let title = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Monitor_traffic.title", fallback: "Monitor traffic")
        }
        internal enum Updates {
          /// No missed security patches or new features
          internal static let description = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Updates.description", fallback: "No missed security patches or new features")
          /// Receive critical updates
          internal static let title = Loc.tr("Localizable", "Routing.Custom_Routing.Tailor_VPN.Updates.title", fallback: "Receive critical updates")
        }
      }
      internal enum YourRules {
        /// Bypass:
        internal static let bypass = Loc.tr("Localizable", "Routing.Custom_Routing.your_rules.bypass", fallback: "Bypass:")
        /// Direction:
        internal static let direction = Loc.tr("Localizable", "Routing.Custom_Routing.your_rules.direction", fallback: "Direction:")
        /// Main server:
        internal static let mainServer = Loc.tr("Localizable", "Routing.Custom_Routing.your_rules.main_server", fallback: "Main server:")
      }
    }
    internal enum EmptyState {
      internal enum Feature1 {
        /// Bypass VPN for specific countries to access local content directly
        internal static let description = Loc.tr("Localizable", "Routing.EmptyState.Feature1.description", fallback: "Bypass VPN for specific countries to access local content directly")
        /// Exclude countries
        internal static let title = Loc.tr("Localizable", "Routing.EmptyState.Feature1.title", fallback: "Exclude countries")
      }
      internal enum Feature2 {
        /// Route specific countries through chosen servers for optimized access
        internal static let description = Loc.tr("Localizable", "Routing.EmptyState.Feature2.description", fallback: "Route specific countries through chosen servers for optimized access")
        /// Direct traffic
        internal static let title = Loc.tr("Localizable", "Routing.EmptyState.Feature2.title", fallback: "Direct traffic")
      }
      internal enum Feature3 {
        /// Create unlimited custom routing configurations for different needs
        internal static let description = Loc.tr("Localizable", "Routing.EmptyState.Feature3.description", fallback: "Create unlimited custom routing configurations for different needs")
        /// Multiple rules
        internal static let title = Loc.tr("Localizable", "Routing.EmptyState.Feature3.title", fallback: "Multiple rules")
      }
      internal enum Feature4 {
        /// Manage how your VPN traffic is routed for each destination
        internal static let description = Loc.tr("Localizable", "Routing.EmptyState.Feature4.description", fallback: "Manage how your VPN traffic is routed for each destination")
        /// Full control
        internal static let title = Loc.tr("Localizable", "Routing.EmptyState.Feature4.title", fallback: "Full control")
      }
    }
    internal enum Routing {
      /// Routing
      internal static let title = Loc.tr("Localizable", "Routing.routing.title", fallback: "Routing")
    }
  }
  internal enum RoutingOnboarding {
    internal enum Button {
      /// Create new rule
      internal static let title = Loc.tr("Localizable", "RoutingOnboarding.Button.Title", fallback: "Create new rule")
    }
    internal enum DirectTraffic {
      /// Bring your favorite online resources closer by routing through your own country
      internal static let description = Loc.tr("Localizable", "RoutingOnboarding.DirectTraffic.Description", fallback: "Bring your favorite online resources closer by routing through your own country")
    }
    internal enum ExcludeCountries {
      /// Local traffic from selected countries will go outside the VPN tunnel
      internal static let description = Loc.tr("Localizable", "RoutingOnboarding.ExcludeCountries.Description", fallback: "Local traffic from selected countries will go outside the VPN tunnel")
    }
    internal enum ExcludeEverything {
      /// Customize which directions use the VPN
      internal static let description = Loc.tr("Localizable", "RoutingOnboarding.ExcludeEverything.Description", fallback: "Customize which directions use the VPN")
      /// Exclude everything
      internal static let title = Loc.tr("Localizable", "RoutingOnboarding.ExcludeEverything.Title", fallback: "Exclude everything")
    }
  }
  internal enum SelectedServer {
    internal enum UpgradeButton {
      /// Upgrade to Premium
      internal static let title = Loc.tr("Localizable", "SelectedServer.upgradeButton.title", fallback: "Upgrade to Premium")
    }
  }
  internal enum Settings {
    /// About
    internal static let aboutSection = Loc.tr("Localizable", "Settings.About_Section", fallback: "About")
    /// New
    internal static let new = Loc.tr("Localizable", "Settings.New", fallback: "New")
    /// Notifications
    internal static let notifications = Loc.tr("Localizable", "Settings.Notifications", fallback: "Notifications")
    /// Privacy Policy
    internal static let privacyPolicy = Loc.tr("Localizable", "Settings.PrivacyPolicy", fallback: "Privacy Policy")
    /// Profile settings
    internal static let profileSection = Loc.tr("Localizable", "Settings.Profile_Section", fallback: "Profile settings")
    /// Rate us
    internal static let rateUs = Loc.tr("Localizable", "Settings.RateUs", fallback: "Rate us")
    /// Select a server
    internal static let selectServer = Loc.tr("Localizable", "Settings.SelectServer", fallback: "Select a server")
    /// Subscriptions
    internal static let subscriptions = Loc.tr("Localizable", "Settings.Subscriptions", fallback: "Subscriptions")
    /// Terms of Service
    internal static let termsOfService = Loc.tr("Localizable", "Settings.TermsOfService", fallback: "Terms of Service")
    /// Settings
    internal static let title = Loc.tr("Localizable", "Settings.Title", fallback: "Settings")
    internal enum KillSwitch {
      /// Blocks all traffic outside the VPN while the VPN is on, including when the connection drops. Devices on your local network stay reachable.
      internal static let description = Loc.tr("Localizable", "Settings.KillSwitch.Description", fallback: "Blocks all traffic outside the VPN while the VPN is on, including when the connection drops. Devices on your local network stay reachable.")
      /// Android blocks traffic outside the VPN only when Always-on VPN and Block connections without VPN are turned on for Duality VPN in the system VPN settings.
      internal static let systemDescription = Loc.tr("Localizable", "Settings.KillSwitch.SystemDescription", fallback: "Android blocks traffic outside the VPN only when Always-on VPN and Block connections without VPN are turned on for Duality VPN in the system VPN settings.")
      /// Kill switch
      internal static let title = Loc.tr("Localizable", "Settings.KillSwitch.Title", fallback: "Kill switch")
    }
  }
  internal enum SigIn {
    /// Continue with
    internal static let `continue` = Loc.tr("Localizable", "SigIn.Continue", fallback: "Continue with")
    /// Or
    internal static let or = Loc.tr("Localizable", "SigIn.Or", fallback: "Or")
  }
  internal enum SignIn {
    /// Forgot password?
    internal static let forgotPassword = Loc.tr("Localizable", "SignIn.ForgotPassword", fallback: "Forgot password?")
    /// Log in
    internal static let titleButton = Loc.tr("Localizable", "SignIn.TitleButton", fallback: "Log in")
    /// Welcome back
    internal static let welcome = Loc.tr("Localizable", "SignIn.Welcome", fallback: "Welcome back")
    internal enum NoAccount {
      /// Don’t have an account?
      internal static let prompt = Loc.tr("Localizable", "SignIn.NoAccount.Prompt", fallback: "Don’t have an account?")
      /// Sign up
      internal static let signUp = Loc.tr("Localizable", "SignIn.NoAccount.SignUp", fallback: "Sign up")
    }
    internal enum Welcome {
      /// Log in to Duality VPN
      internal static let subtitle = Loc.tr("Localizable", "SignIn.Welcome.Subtitle", fallback: "Log in to Duality VPN")
    }
  }
  internal enum SignUp {
    /// Create an account to use Duality VPN.
    internal static let subtitle = Loc.tr("Localizable", "SignUp.Subtitle", fallback: "Create an account to use Duality VPN.")
    /// Sign up
    internal static let titleButton = Loc.tr("Localizable", "SignUp.TitleButton", fallback: "Sign up")
    /// Welcome
    internal static let welcome = Loc.tr("Localizable", "SignUp.Welcome", fallback: "Welcome")
    /// Sign up with Apple
    internal static let withApple = Loc.tr("Localizable", "SignUp.WithApple", fallback: "Sign up with Apple")
    /// Sign up with e-mail
    internal static let withEmail = Loc.tr("Localizable", "SignUp.WithEmail", fallback: "Sign up with e-mail")
    /// Sign up with Google
    internal static let withGoogle = Loc.tr("Localizable", "SignUp.WithGoogle", fallback: "Sign up with Google")
    internal enum Account {
      /// Already have an account?
      internal static let prompt = Loc.tr("Localizable", "SignUp.Account.Prompt", fallback: "Already have an account?")
      /// Log in
      internal static let signIn = Loc.tr("Localizable", "SignUp.Account.SignIn", fallback: "Log in")
    }
    internal enum Registration {
      /// I agree to the %1$@: bandwidth data is collected to improve the service and the network.
      internal static func bandwidth(_ p1: Any) -> String {
        return Loc.tr("Localizable", "SignUp.Registration.Bandwidth", String(describing: p1), fallback: "I agree to the %1$@: bandwidth data is collected to improve the service and the network.")
      }
      /// Bandwidth Collection Policy
      internal static let bandwidthPolicy = Loc.tr("Localizable", "SignUp.Registration.BandwidthPolicy", fallback: "Bandwidth Collection Policy")
      /// I agree to the %1$@.
      internal static func privacy(_ p1: Any) -> String {
        return Loc.tr("Localizable", "SignUp.Registration.Privacy", String(describing: p1), fallback: "I agree to the %1$@.")
      }
      /// Privacy Policy
      internal static let privacyPolicy = Loc.tr("Localizable", "SignUp.Registration.PrivacyPolicy", fallback: "Privacy Policy")
      /// I agree to the %1$@: I will not break the laws of the country where I use the service, and I will pay for it.
      internal static func toC(_ p1: Any) -> String {
        return Loc.tr("Localizable", "SignUp.Registration.ToC", String(describing: p1), fallback: "I agree to the %1$@: I will not break the laws of the country where I use the service, and I will pay for it.")
      }
      /// Registration
      internal static let welcome = Loc.tr("Localizable", "SignUp.Registration.Welcome", fallback: "Registration")
    }
  }
  internal enum Subscriptions {
    /// Your purchase is being processed. It will be activated as soon as the payment is confirmed.
    internal static let purchasePending = Loc.tr("Localizable", "Subscriptions.PurchasePending", fallback: "Your purchase is being processed. It will be activated as soon as the payment is confirmed.")
    /// %1$@ = billed price of the selected subscription, %2$@ = Subscriptions.Monthly.label or Subscriptions.Yearly.label.
    internal static func renewalTerms(_ p1: Any, _ p2: Any) -> String {
      return Loc.tr("Localizable", "Subscriptions.RenewalTerms", String(describing: p1), String(describing: p2), fallback: "%1$@ %2$@, auto-renews. Cancel anytime in Settings.")
    }
    /// Plans
    internal static let title = Loc.tr("Localizable", "Subscriptions.title", fallback: "Plans")
    internal enum Basic {
      /// Servers worldwide
      internal static let description = Loc.tr("Localizable", "Subscriptions.Basic.description", fallback: "Servers worldwide")
      /// Unlimited speed
      internal static let description2 = Loc.tr("Localizable", "Subscriptions.Basic.description2", fallback: "Unlimited speed")
      /// A limited number of users per server
      internal static let description3 = Loc.tr("Localizable", "Subscriptions.Basic.description3", fallback: "A limited number of users per server")
    }
    internal enum Feature {
      /// No logs
      internal static let noLogs = Loc.tr("Localizable", "Subscriptions.Feature.NoLogs", fallback: "No logs")
      /// %1$@ = maxDevices from plans (marketing metadata, not backend-enforced).
      internal static func upTo(_ p1: Any) -> String {
        return Loc.tr("Localizable", "Subscriptions.Feature.UpTo", String(describing: p1), fallback: "Up to %1$@ devices")
      }
    }
    internal enum Free {
      /// Active until:
      internal static let activeUntil = Loc.tr("Localizable", "Subscriptions.Free.ActiveUntil", fallback: "Active until:")
      /// Lifetime subscription:
      internal static let lifetimeSubscription = Loc.tr("Localizable", "Subscriptions.Free.LifetimeSubscription", fallback: "Lifetime subscription:")
      /// Renewal date:
      internal static let renewalDate = Loc.tr("Localizable", "Subscriptions.Free.RenewalDate", fallback: "Renewal date:")
    }
    internal enum Monthly {
      /// per month
      internal static let label = Loc.tr("Localizable", "Subscriptions.Monthly.label", fallback: "per month")
    }
    internal enum Package {
      /// Basic monthly data grant. Paid tiers are unlimited (plans.basic bandwidthModel=unlimited).
      internal static let unlimited = Loc.tr("Localizable", "Subscriptions.Package.Unlimited", fallback: "Unlimited")
    }
    internal enum Premium {
      /// All Basic features
      internal static let description = Loc.tr("Localizable", "Subscriptions.Premium.description", fallback: "All Basic features")
      /// GeoIP routing
      internal static let description3 = Loc.tr("Localizable", "Subscriptions.Premium.description3", fallback: "GeoIP routing")
    }
    internal enum Segment {
      /// Monthly
      internal static let monthly = Loc.tr("Localizable", "Subscriptions.Segment.monthly", fallback: "Monthly")
      /// Yearly
      internal static let yearly = Loc.tr("Localizable", "Subscriptions.Segment.yearly", fallback: "Yearly")
    }
    internal enum Subscriptions {
      /// Subscription
      internal static let title = Loc.tr("Localizable", "Subscriptions.Subscriptions.title", fallback: "Subscription")
    }
    internal enum Yearly {
      /// per year
      internal static let label = Loc.tr("Localizable", "Subscriptions.Yearly.label", fallback: "per year")
    }
    internal enum Button {
      /// Buy
      internal static let title = Loc.tr("Localizable", "Subscriptions.button.title", fallback: "Buy")
    }
  }
  internal enum VPNError {
    /// We can’t provide the service right now because of an internal error.
    internal static let configurationVerificationFailed = Loc.tr("Localizable", "VPNError.configurationVerificationFailed", fallback: "We can’t provide the service right now because of an internal error.")
    /// The operation was explicitly cancelled.
    internal static let explicitlyCancelled = Loc.tr("Localizable", "VPNError.explicitly_cancelled", fallback: "The operation was explicitly cancelled.")
    /// File writing permission is denied.
    internal static let fileWritingDenied = Loc.tr("Localizable", "VPNError.file_writing_denied", fallback: "File writing permission is denied.")
  }
  internal enum WindowAction {
    internal enum Close {
      /// Do you really want to quit Duality VPN? The VPN connection will be closed.
      internal static let title = Loc.tr("Localizable", "WindowAction.close.title", fallback: "Do you really want to quit Duality VPN? The VPN connection will be closed.")
      internal enum NoButton {
        /// No
        internal static let title = Loc.tr("Localizable", "WindowAction.close.noButton.title", fallback: "No")
      }
      internal enum YesButton {
        /// Yes
        internal static let title = Loc.tr("Localizable", "WindowAction.close.yesButton.title", fallback: "Yes")
      }
    }
  }
  internal enum Subscription {
    /// The product information is invalid.
    internal static let errorInvalidProduct = Loc.tr("Localizable", "subscription.error_invalid_product", fallback: "The product information is invalid.")
    /// Subscription error messages
    internal static let errorNetwork = Loc.tr("Localizable", "subscription.error_network", fallback: "A network error occurred. Please check your connection.")
    /// The payment failed. Please try again.
    internal static let errorPaymentFailed = Loc.tr("Localizable", "subscription.error_payment_failed", fallback: "The payment failed. Please try again.")
    /// Unable to fetch product information.
    internal static let errorProductFetchFailed = Loc.tr("Localizable", "subscription.error_product_fetch_failed", fallback: "Unable to fetch product information.")
    /// Failed to restore previous purchases.
    internal static let errorRestorePurchasesFailed = Loc.tr("Localizable", "subscription.error_restore_purchases_failed", fallback: "Failed to restore previous purchases.")
    /// A server error occurred. Please try again later.
    internal static let errorServer = Loc.tr("Localizable", "subscription.error_server", fallback: "A server error occurred. Please try again later.")
    /// Validation failed. Please verify your information.
    internal static let errorValidationFailed = Loc.tr("Localizable", "subscription.error_validation_failed", fallback: "Validation failed. Please verify your information.")
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension Loc {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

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
