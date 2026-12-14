@testable import Duality_VPN
import Foundation
import Quick
import Nimble

class EnvironmentFileSpec: QuickSpec {
    override class func spec() {
        describe("Environment file") {
            let complete: [String: Any] = [
                "env": "dev",
                "terms_and_conditions_url": "https://example.com/legal/tos",
                "privacy_policy_url": "https://example.com/legal/privacy",
                "bandwidth_policy_url": "https://example.com/legal/bandwidth",
                "app_store_url": "itms-apps://itunes.apple.com/app/id0000000000",
                "api_touch_endpoint": "https://api.example.com",
                "api_endpoints": "https://api.example.com, https://api-fallback.example.com",
                "connectivity_config_url": "https://api.example.com/hosts.enc",
                "encryption_password": "p//ss $(word)",
                "encryption_salt": "c2FsdC8vKz0=",
                "encryption_iv": "aXYvLys9PQ==",
                "adapty_api_key": "example-key",
                "adapty_placements_ids": "first,second",
                "appsflyer_dev_key": "example-key",
                "appsflyer_one_link_id": "example",
                "appsflyer_one_link_domain": "invite.example.com",
                "appsflyer_app_id": "id0000000000",
                "firebase_api_key": "Aexample-key-00000000000000000000000000",
                "firebase_app_id": "1:000000000000:ios:0000000000000000",
                "firebase_messaging_sender_id": "000000000000",
                "firebase_project_id": "example-project",
                "firebase_storage_bucket": "example-project.appspot.com",
                "firebase_client_id": "000000000000-example.apps.googleusercontent.com",
                "firebase_reversed_client_id": "com.googleusercontent.apps.000000000000-example",
                "a_key_the_app_does_not_know": "ignored"
            ]

            func file(_ change: (inout [String: Any]) -> Void = { _ in }) throws -> EnvironmentFile {
                var object = complete
                change(&object)
                let data = try JSONSerialization.data(withJSONObject: object)
                return try JSONDecoder().decode(EnvironmentFile.self, from: data)
            }

            it("reads the backend addresses in the written order") {
                let endpoints = try BackendEndpoints(file: try file())

                expect(endpoints.environment).to(equal(.dev))
                expect(endpoints.touchEndpoint).to(equal(URL(string: "https://api.example.com")))
                expect(endpoints.apiEndpoints).to(equal([
                    URL(string: "https://api.example.com")!,
                    URL(string: "https://api-fallback.example.com")!
                ]))
                expect(endpoints.connectionConfigURL).to(equal(URL(string: "https://api.example.com/hosts.enc")))
            }

            it("reads the decryption values unchanged") {
                let secrets = try ConfigDecryptionSecrets(file: try file())

                expect(secrets.password).to(equal("p//ss $(word)"))
                expect(secrets.saltBase64).to(equal("c2FsdC8vKz0="))
                expect(secrets.ivBase64).to(equal("aXYvLys9PQ=="))
            }

            it("reads the Adapty, AppsFlyer and Firebase parts") {
                let environment = try file()

                expect(try AdaptyConfig(file: environment).placementsIds).to(equal(["first", "second"]))
                expect(try AppsFlyerConfig(file: environment).oneLinkDomain).to(equal("invite.example.com"))
                expect(try FirebaseConfig(file: environment).googleAppID).to(equal("1:000000000000:ios:0000000000000000"))
                expect(try AppStoreLink(file: environment).url.scheme).to(equal("itms-apps"))
                expect(try LegalLinks(file: environment).privacyPolicyURL)
                    .to(equal(URL(string: "https://example.com/legal/privacy")))
            }

            it("reports a key that is absent") {
                let environment = try file { $0["encryption_salt"] = nil }

                expect { try ConfigDecryptionSecrets(file: environment) }
                    .to(throwError(EnvironmentFileError.missing(key: "encryption_salt")))
            }

            it("reports a key that is empty") {
                let environment = try file { $0["adapty_api_key"] = "" }

                expect { try AdaptyConfig(file: environment) }
                    .to(throwError(EnvironmentFileError.missing(key: "adapty_api_key")))
            }

            it("reports a value that is not a string") {
                let environment = try file { $0["appsflyer_dev_key"] = 42 }

                expect { try AppsFlyerConfig(file: environment) }
                    .to(throwError(EnvironmentFileError.missing(key: "appsflyer_dev_key")))
            }

            it("keeps the other parts readable when one key is absent") {
                let environment = try file { $0["firebase_app_id"] = nil }

                expect { try FirebaseConfig(file: environment) }
                    .to(throwError(EnvironmentFileError.missing(key: "firebase_app_id")))
                expect { try BackendEndpoints(file: environment) }.notTo(throwError())
            }

            it("reports an address that is not a URL") {
                let environment = try file { $0["api_endpoints"] = "https://api.example.com,not a url" }

                expect { try BackendEndpoints(file: environment) }
                    .to(throwError(EnvironmentFileError.malformed(key: "api_endpoints")))
            }

            it("reports an unknown environment name") {
                let environment = try file { $0["env"] = "staging" }

                expect { try BackendEndpoints(file: environment) }
                    .to(throwError(EnvironmentFileError.malformed(key: "env")))
            }

            it("reports a Firebase app id of a shape Firebase rejects") {
                let environment = try file { $0["firebase_app_id"] = "example-app-id" }

                expect { try FirebaseConfig(file: environment) }
                    .to(throwError(EnvironmentFileError.malformed(key: "firebase_app_id")))
            }

            it("reports a Firebase API key of a shape Firebase rejects") {
                let environment = try file { $0["firebase_api_key"] = "example-key" }

                expect { try FirebaseConfig(file: environment) }
                    .to(throwError(EnvironmentFileError.malformed(key: "firebase_api_key")))
            }

            it("reports a bundle without the file") {
                expect { try EnvironmentFile(bundle: Bundle(for: EnvironmentFileSpec.self)) }
                    .to(throwError(EnvironmentFileError.fileNotFound(name: "AppEnvironment")))
            }
        }
    }
}
