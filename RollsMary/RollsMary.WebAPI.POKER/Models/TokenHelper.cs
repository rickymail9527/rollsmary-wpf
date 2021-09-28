using JWT;
using JWT.Algorithms;
using JWT.Serializers;
using System;
using System.Collections.Generic;
using System.Web.Script.Serialization;

namespace RollsMary.WebAPI.POKER.Models {

    public class TokenHelper {
        public static string SecretKey = "TW9zaGVFcmV6UHJpdmF0ZUtleQ==";
        private static JavaScriptSerializer myJson = new JavaScriptSerializer();
        public string GenToken(TokenInfo M) {
            var payload = new Dictionary<string, dynamic>
                {
                {"TelCode", M.TelCode},
                {"Tel", M.Tel},
                {"Source", M.Source},
                {"CreatedAt",DateTime.UtcNow.AddHours(8)}
            };
            IJwtAlgorithm algorithm = new HMACSHA256Algorithm();
            IJsonSerializer serializer = new JsonNetSerializer();
            IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
            IJwtEncoder encoder = new JwtEncoder(algorithm, serializer, urlEncoder);
            return encoder.Encode(payload, SecretKey);
        }

        public TokenInfo DecodeToken(string token) {
            try {
                var json = GetTokenJson(token);
                TokenInfo info = myJson.Deserialize<TokenInfo>(json);
                return info;
            } catch (Exception) {

                throw;
            }
        }

        public string GetTokenJson(string token) {
            try {
                IJsonSerializer serializer = new JsonNetSerializer();
                IDateTimeProvider provider = new UtcDateTimeProvider();
                IJwtValidator validator = new JwtValidator(serializer, provider);
                IBase64UrlEncoder urlEncoder = new JwtBase64UrlEncoder();
                IJwtDecoder decoder = new JwtDecoder(serializer, validator, urlEncoder);
                var json = decoder.Decode(token, SecretKey, verify: true);
                return json;
            } catch (Exception) {
                throw;
            }
        }
    }
}
