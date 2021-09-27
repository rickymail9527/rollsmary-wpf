using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCardCreditIdentLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCardCreditIdentLst() {
            __lst.Add(new Option() { Key = "NONAUTH", Title = Lang.wAgentCardIdentTypeNonAuth });
            __lst.Add(new Option() { Key = "AUTH", Title = Lang.global_btnNewAuthorize });
            __lst.Add(new Option() { Key = "OWNER", Title = Lang.global_AuthIdentityOWNER });
            __lst.Add(new Option() { Key = "BOSS", Title = Lang.global_AuthIdentityBOSS });
            __lst.Add(new Option() { Key = "STAFF", Title = Lang.global_AuthIdentitySTAFF });
            __lst.Add(new Option() { Key = "ASSISTANT", Title = Lang.global_AuthIdentityASSISTANT });
            __lst.Add(new Option() { Key = "FAMILY", Title = Lang.global_AuthIdentityFAMILY });
            __lst.Add(new Option() { Key = "PARTNER", Title = Lang.global_AuthIdentityPARTNER });
            __lst.Add(new Option() { Key = "CLIENT", Title = Lang.txtCustomer });
            __lst.Add(new Option() { Key = "WARRANTOR", Title = Lang.global_AuthIdentityWARRANTOR });
            __lst.Add(new Option() { Key = "MARKETNG", Title = Lang.global_AuthIdentityMARKET });
            __lst.Add(new Option() { Key = "DIRECTOR", Title = Lang.global_AuthIdentityDIRECTOR });
            __lst.Add(new Option() { Key = "MDBOSS", Title = Lang.txtMDBoss });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.global_AuthIdentityOWNER });
            __lst.Add(new Option() { Key = "CUST", Title = Lang.txtCustomer });
            __lst.Add(new Option() { Key = "CRM_CUST", Title = Lang.txtCRMCustomer });
            __lst.Add(new Option() { Key = "PERSONAL", Title = Lang.txtPersonalAuth });
            __lst.Add(new Option() { Key = "APPSAUTH", Title = Lang.txtAppsAuth });
            __lst.Add(new Option() { Key = "LIMOAUTH", Title = Lang.txtLimoAuth });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}