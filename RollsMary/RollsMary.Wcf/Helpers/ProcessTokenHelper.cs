using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Threading.Tasks;
using System.Web;
using JWT;
using JWT.Algorithms;
using JWT.Serializers;
using Org.BouncyCastle.Crypto;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.OpenSsl;
using Org.BouncyCastle.Security;

namespace RollsMary.Wcf.Helpers {
    public class ProcessTokenHelper {
        private readonly string publicKey;
        private readonly string privateKeyFilePath;
        private const string issuer = "PNB Auth";
        public ProcessTokenHelper() {
            publicKey = @"﻿-----BEGIN PUBLIC KEY-----
                        MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA2BFPAuRyOZU5ejUAbh0x
                        9L8XnnYrvvV8O0BVjy7FWnZIuGxPh2zmLcHFYw+QO7i32Og4D7z03PpqExm1PbSG
                        M9ZxFy24bhFbu1S9u8l4rW1WIcxzXgSF/fnu8KUVHEZRJ1eJCOw2NPvxv+YuZkX0
                        8X+qlb8gCayHtDSzd6pomDbtqUq2qfU8XWx87uA9P7QPn2e/s+8JLs2cv2YnjV2X
                        GF1iPNwADeF2O7Lc3QWzXYqg6c15SXSKnX1l8E6L4wsl6jC3+znZ3jwo7T9/c4yE
                        NUmZT2ZTLCHwzmpWsT76V7J9eQ9D+gy0FPQkMqqFkAPQgUHyUx02BbaP3ltqZIWg
                        hwIDAQAB
                        -----END PUBLIC KEY-----
                        ";
            privateKeyFilePath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "process_token_key.pem");
        }
        private async Task<RSACryptoServiceProvider> CreateProvider(TextReader tr) {
            AsymmetricCipherKeyPair keyPair;
            var pr = new PemReader(tr);
            keyPair = (AsymmetricCipherKeyPair)pr.ReadObject();
            var rsaParams = DotNetUtilities.ToRSAParameters((RsaPrivateCrtKeyParameters)keyPair.Private);
            var provider = new RSACryptoServiceProvider();
            provider.ImportParameters(rsaParams);
            return provider;
        }
        private async Task<RSACryptoServiceProvider> GetPrivateKey() {
            RSACryptoServiceProvider provider;
            using (var sr = new StreamReader(privateKeyFilePath)) {
                provider = await CreateProvider(sr);
            }
            return provider;
        }

        private async Task<RSACryptoServiceProvider> GetPublicKey() {
            RSACryptoServiceProvider provider;
            using (var sr = new StringReader(publicKey)) {
                provider = await CreateProvider(sr);
            }
            return provider;
        }

        private IDictionary<string, object> JsonPayload(DateTimeOffset startDate, int expireDays = 30) {

            var payload = new Dictionary<string, object> {
                { "iss",issuer},
                { "sub","StarEmpire"},
                { "CompanyNO", 55 },
                { "CompnayName", "StarEmpire" },
                { "StartDate", startDate.UtcDateTime},
                { "DueDate", startDate.UtcDateTime.AddDays(expireDays)},
                { "AlarmStartDate", startDate.UtcDateTime.AddDays(expireDays-10) },
                { "ExpireDays", expireDays },
                { "exp", startDate.AddDays(expireDays).ToUnixTimeSeconds() }
            };
            return payload;
        }

        public async Task<string> GenerateToken(DateTimeOffset startDate, int expireDays = 30) {
            var certificate = await GetPublicKey();
            IJwtAlgorithm algorithm = new RS256Algorithm(certificate);
            IJsonSerializer serializer = new JsonNetSerializer();
            IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
            IJwtEncoder encoder = new JwtEncoder(algorithm, serializer, urlEncoder);
            const string key = null;
            var token = encoder.Encode(JsonPayload(startDate, expireDays), key);
            return token;
        }

        public async Task<IDictionary<string, object>> DecrypteToken(string token) {
            var certificate = await GetPrivateKey();
            IJsonSerializer serializer = new JsonNetSerializer();
            IDateTimeProvider provider = new UtcDateTimeProvider();
            IJwtValidator validator = new JwtValidator(serializer, provider);
            IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
            IJwtAlgorithm algorithm = new RS256Algorithm(certificate);
            IJwtDecoder decoder = new JwtDecoder(serializer, validator, urlEncoder, algorithm);
            const string key = null;
            return decoder.DecodeToObject<IDictionary<string, object>>(token, key);
        }
    }
}
