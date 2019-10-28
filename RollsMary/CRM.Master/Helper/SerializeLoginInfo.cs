using Newtonsoft.Json;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;

namespace CRM.Master.Helper {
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
}
