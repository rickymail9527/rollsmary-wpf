using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Newtonsoft.Json;
using RollsMary.Share.Global;

namespace RollsMary.Others.Helper {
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
                ((IDictionary<String, Object>)DynamicObj).Add("wApprovalComp", SysInfo.mSysTable.Where(w => w.wItemCode == "CA_APPROVAL_COMP" && w.wCompNo == LoginInfo.wCompMainNo && w.wType == "SYS" && w.wValue == "Y").Any());
                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            } catch {
                return string.Empty;
            }
        }

        public static string SerializeRoleFunctionList() {
            try {
                return JsonConvert.SerializeObject(LoginInfo.RoleFunctionList);
            } catch {
                return string.Empty;
            }
        }
    }

    static class SerializeFilterInfo {
        public static string ToJson(object data) {
            try {
                PropertyInfo[] fields = typeof(Base.Model.ApprovalFilterModel).GetProperties();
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
