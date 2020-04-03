using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestCustTypeLst {
        private static List<Option> _lst = new List<Option>();
        /*        
        動作
        OWNER   - 戶主
        BOSS    - 幕老
        AUTH    - 授權人
        CUST    - 客人
        OTHER   - 其他
        */

        static RequestCustTypeLst() {
            _lst.Add(new Option() { Key = "OWNER", Title = Lang.AuthIdentityOWNER });
            _lst.Add(new Option() { Key = "BOSS", Title = Lang.AuthIdentityBOSS });
            _lst.Add(new Option() { Key = "AUTH", Title = Lang.AuthIdentityAUTH });
            _lst.Add(new Option() { Key = "CUST", Title = Lang.global_txtCustomer });
            _lst.Add(new Option() { Key = "WALKIN", Title = Lang.global_txtCustomer });
            _lst.Add(new Option() { Key = "OTHER", Title = Lang.global_txtAuOther });
        }

        public static List<Option> Options { get { return _lst; } }

    }
}
