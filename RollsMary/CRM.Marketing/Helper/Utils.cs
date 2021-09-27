using Newtonsoft.Json;

namespace CRM.Marketing.Helper {
    static class Utils {
        public static Tout CopyTo<Tin, Tout>(Tin instance) where Tin : class where Tout : class, new() {
            return instance == null || instance is Tout ? instance as Tout : JsonConvert.DeserializeObject<Tout>(JsonConvert.SerializeObject(instance));
        }
    }
}
