using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;

namespace RollsMary.Base.Helper {

    class SerializeLoginInfo
    {
        public static string ToJson()
        {
            try
            {
                PropertyInfo[] fields = typeof(LoginInfo).GetProperties();
                PropertyInfo[] filteredFields = fields.Where(field => field.Name != "RoleFunctionList").ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields)
                {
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
            }
            catch
            {
                return string.Empty;
            }
        }
    }

    class SerializeAgentCodeIn {
        public static string ToJson(string agentCodeIn) {
            try {
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                ((IDictionary<String, Object>)DynamicObj).Add("agentCodeIn", agentCodeIn);

                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            } catch {
                return string.Empty;
            }
        }
    }

    class SerializePreferenceTranInfo
    {
        public static string ToJson(object data)
        {
            try
            {
                PropertyInfo[] fields = typeof(Base.Model.PreferenceTranModel).GetProperties();
                PropertyInfo[] filteredFields = fields.ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields)
                {
                    ((IDictionary<String, Object>)DynamicObj).Add(field.Name, field.GetValue(data));
                    i++;
                };

                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            }
            catch
            {
                return string.Empty;
            }
        }
    }

    class SerializePreferenceProfile
    {
        public static string ToJson(object data)
        {
            try
            {
                PropertyInfo[] fields = typeof(Base.Model.PreferenceProfileModel).GetProperties();
                PropertyInfo[] filteredFields = fields.ToArray();
                dynamic DynamicObj = new System.Dynamic.ExpandoObject();
                int i = 0;
                foreach (PropertyInfo field in filteredFields)
                {
                    ((IDictionary<String, Object>)DynamicObj).Add(field.Name, field.GetValue(data));
                    i++;
                };

                string _str = JsonConvert.SerializeObject(DynamicObj);
                return _str;
            }
            catch
            {
                return string.Empty;
            }
        }
    }
}
