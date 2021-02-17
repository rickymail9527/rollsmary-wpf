using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.Extension {
    public static class ObjectExtension {
        public static string ToJson(this object obj) {
            if (obj == null)
                return null;

            JsonSerializerSettings settings = new JsonSerializerSettings();
            //settings.ContractResolver = new ByPassMemberExceptionContractResolver();
            settings.Formatting = Formatting.Indented;

            return JsonConvert.SerializeObject(obj, settings);


            //return JsonConvert.SerializeObject(obj, Formatting.Indented, new MemberExceptionJsonConverter());
        }
    }
}