using Newtonsoft.Json;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;

namespace RollsMary.Marketing.Helpers {
    class SerializeLoginInfo {
        public static string ToJson() {
            try {
                PropertyInfo[] fields = typeof(LoginInfo).GetProperties();
                PropertyInfo[] filteredFields = fields.Where(field => field.Name != "RoleFunctionList").ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields) {
                    if (field.Name == "wExternalIPSite1" ||
                        field.Name == "wExternalIPSite2" ||
                        field.Name == "wPrinterExp" ||
                        field.Name == "wCompEName" ||
                        field.Name == "wLineGrpCompEName" ||
                        field.Name == "wImgUrl"
                        )
                        continue;

                    ((IDictionary<String, Object>)DynamicObj).Add(field.Name, field.GetValue(null));
                    i++;
                };
                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            } catch {
                return string.Empty;
            }
        }
    }

    static class SerializeMDAgentInfo {
        public static string ToJson(object data) {
            try {
                PropertyInfo[] fields = typeof(Base.Model.MDAgentInfoModel).GetProperties();
                PropertyInfo[] filteredFields = fields.ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields) {
                    ((IDictionary<String, Object>)DynamicObj).Add(field.Name, field.GetValue(data));
                    i++;
                };

                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            } catch {
                return string.Empty;
            }
        }
    }

    static class SerializeFilterInfo {
        public static string ToJson(object data) {
            try {
                PropertyInfo[] fields = typeof(Base.Model.PreferenceProfileFilterModel).GetProperties();
                PropertyInfo[] filteredFields = fields.ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields) {
                    ((IDictionary<String, Object>)DynamicObj).Add(field.Name, field.GetValue(data));
                    i++;
                };

                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            } catch {
                return string.Empty;
            }
        }
    }
}
