using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Threading.Tasks;
using System.Web;
using JWT;
using JWT.Algorithms;
using JWT.Exceptions;
using JWT.Serializers;
using Newtonsoft.Json;
using NLog;
using Org.BouncyCastle.Crypto;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.OpenSsl;
using Org.BouncyCastle.Security;

namespace RollsMary.Wcf.Helpers {
    public class PayloadData {
        public string iss { get; set; }
        public string sub { get; set; }
        public long iat { get; set; }
        public long exp { get; set; }
        //public int CompanyNO { get; set; }
        //public string CompanyName { get; set; }
        //public DateTimeOffset StartDate { get; set; }
        //public DateTimeOffset DueDate { get; set; }
        //public DateTimeOffset AlarmStartDate { get; set; }
        public DateTimeOffset AlertDayBeforeExpiration { get; set; }
        //public int ExpireDays { get; set; }
    }
    public class ProcessTokenHelper {
        private readonly string publicKey;
        private readonly string privateKeyFilePath;
        private const string issuer = "PNB Auth";
        private readonly ILogger logger;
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
            logger = LogManager.GetLogger("requestLogger");
        }
        private RSACryptoServiceProvider CreateProvider(TextReader tr, bool isPublicKey) {
            var pr = new PemReader(tr);
            RSAParameters rsaParams;
            var provider = new RSACryptoServiceProvider();
            try {
                if (!isPublicKey) {
                    var keyPair = pr.ReadObject() as RsaPrivateCrtKeyParameters;
                    rsaParams = DotNetUtilities.ToRSAParameters(keyPair);
                }
                else {
                    var keyPair = pr.ReadObject() as AsymmetricKeyParameter;
                    rsaParams = DotNetUtilities.ToRSAParameters((RsaKeyParameters)keyPair);
                }
                provider.ImportParameters(rsaParams);
            }
            catch (Exception ex) {
                throw new Exception(ex.Message);
            }
            return provider;
        }
        private RSACryptoServiceProvider GetPrivateKey() {
            RSACryptoServiceProvider provider;
            using (var sr = new StreamReader(privateKeyFilePath)) {
                provider = CreateProvider(sr, false);
            }
            return provider;
        }
        private RSACryptoServiceProvider GetPublicKey() {
            RSACryptoServiceProvider provider;
            using (var sr = new StringReader(publicKey)) {
                provider = CreateProvider(sr, true);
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
        private PayloadData SetPayload(DateTimeOffset startDate, int expireDays = 30) {
            return new PayloadData {
                iss = issuer,
                sub = "StarEmpire",
                iat = startDate.ToUnixTimeSeconds(),
                exp = startDate.AddDays(expireDays).ToUnixTimeSeconds(),
                //CompanyNO = 55,
                //CompanyName = "StarEmpire",
                //StartDate = startDate.UtcDateTime,
                //DueDate = startDate.UtcDateTime.AddDays(expireDays),
                //AlarmStartDate = startDate.UtcDateTime.AddDays(expireDays - 10),
                //ExpireDays = expireDays
                AlertDayBeforeExpiration = startDate.AddDays(expireDays - 10).ToUniversalTime()
            };
        }
        public string GenerateToken(DateTimeOffset startDate, int expireDays = 30) {
            var certificate = GetPrivateKey();
            IJwtAlgorithm algorithm = new RS256Algorithm(certificate, certificate);
            IJsonSerializer serializer = new JsonNetSerializer();
            IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
            IJwtEncoder encoder = new JwtEncoder(algorithm, serializer, urlEncoder);
            const string key = null;
            try {
                var token = encoder.Encode(SetPayload(startDate, expireDays), key);
                return token;
            }
            catch (Exception ex) {
                throw new Exception(ex.Message);
            }
        }
        public PayloadData DecrypteToken(string token, bool isWithKey = false) {
            IJsonSerializer serializer = new JsonNetSerializer();
            IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
            IJwtDecoder decoder;
            if (isWithKey) {
                var certificate = GetPublicKey();
                IDateTimeProvider provider = new UtcDateTimeProvider();
                IJwtValidator validator = new JwtValidator(serializer, provider);
                IJwtAlgorithm algorithm = new RS256Algorithm(certificate);
                decoder = new JwtDecoder(serializer, validator, urlEncoder, algorithm);
            }
            else {
                decoder = new JwtDecoder(serializer, urlEncoder);
            }
            const string key = null;
            try {
                var payload = decoder.Decode(token, verify: isWithKey);
                if (payload == null) {
                    throw new Exception("not resolve payload");
                }
                return JsonConvert.DeserializeObject<PayloadData>(payload);
            }
            catch (TokenNotYetValidException) {
                Console.WriteLine("Token is not valid yet");
                throw new Exception("Token is not valid yet");
            }
            catch (TokenExpiredException) {
                Console.WriteLine("Token has expired");
                throw new Exception("Token has expired");
            }
            catch (SignatureVerificationException) {
                Console.WriteLine("Token has invalid signature");
                throw new Exception("Token has invalid signature");
            }
            catch (Exception ex) {
                throw new Exception(ex.Message);
            }

        }
    }
}
