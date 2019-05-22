using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.Extend.SMS {
    [DataContract]
    public abstract class SMSRecoveryBaseModel {


    }

    public class GenericSMSRecoveryModel {

        public Dictionary<string, object> dict = new Dictionary<string, object>();

        public string jsonString = string.Empty;

        public GenericSMSRecoveryModel(params object[] list) {
            foreach (var model in list) {
                Type type = model.GetType();
                dict.Add(type.IsGenericType ? type.GetGenericArguments()[0].Name : type.Name, model);
            }
        }

        public GenericSMSRecoveryModel(string json) {
            jsonString = json;
        }

        public void Serialize() {
            jsonString = JsonConvert.SerializeObject(dict);
        }

        public void Deserialize() {
            dict = JsonConvert.DeserializeObject<Dictionary<string, object>>(jsonString);
        }
    }
}
