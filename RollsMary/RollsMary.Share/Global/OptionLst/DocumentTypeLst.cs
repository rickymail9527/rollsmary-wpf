using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class DocumentTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __MDAgentDocLst = new List<Option>();

        static DocumentTypeLst() {

            __lst.Add(new Option() { Key = "PHOTO", Title = Lang.wPhoto });
            __lst.Add(new Option() { Key = "PASSPORT", Title = Lang.wIDType_Passport });
            __lst.Add(new Option() { Key = "ID", Title = Lang.wIDType_ID });
            __lst.Add(new Option() { Key = "PERMIT", Title = Lang.wIDType_PERMIT });
            __lst.Add(new Option() { Key = "APPLICATION", Title = Lang.txtUploadAppForm });
            __lst.Add(new Option() { Key = "SIGNATURE", Title = Lang.txtSignature });
            __lst.Add(new Option() { Key = "WeChat", Title = Lang.txtWeChatQR });
            __lst.Add(new Option() { Key = "DOC", Title = Lang.txtDocument });
            __lst.Add(new Option() { Key = "ASSET", Title = Lang.txtAssetsRecord });
            __lst.Add(new Option() { Key = "OTHER", Title = Lang.txtOther });
            __lst.Add(new Option() { Key = "CONTRACT", Title = Lang.txtContract });
            __lst.Add(new Option() { Key = "RECORD", Title = Lang.txtRecord });
            __lst.Add(new Option() { Key = "CC_DOC", Title = Lang.txtDocument });
            __lst.Add(new Option() { Key = "MD_CONTRACT", Title = Lang.txtMD_CONTRACT });
            __lst.Add(new Option() { Key = "MD_PROMISSORY_DOC", Title = Lang.txtMD_PROMISSORY_DOC });
            __lst.Add(new Option() { Key = "MD_CHEQUE_DOC", Title = Lang.txtMD_CHEQUE_DOC });
            __lst.Add(new Option() { Key = "MD_PROMISSORY", Title = Lang.txtMD_PROMISSORY });
            __lst.Add(new Option() { Key = "MD_CHEQUE", Title = Lang.txtMD_CHEQUE });
            //__lst.Add(new Option() { Key = "MD_AGENT_DOC", Title = Lang.txtMDAgentDocument });

            __MDAgentDocLst.Add(new Option() { Key = "MD_CONTRACT", Title = Lang.txtMD_CONTRACT });
            __MDAgentDocLst.Add(new Option() { Key = "MD_PROMISSORY_DOC", Title = Lang.txtMD_PROMISSORY_DOC });
            __MDAgentDocLst.Add(new Option() { Key = "MD_CHEQUE_DOC", Title = Lang.txtMD_CHEQUE_DOC });
            __MDAgentDocLst.Add(new Option() { Key = "MD_PROMISSORY", Title = Lang.txtMD_PROMISSORY });
            __MDAgentDocLst.Add(new Option() { Key = "MD_CHEQUE", Title = Lang.txtMD_CHEQUE });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> MDAgentOption { get { return __MDAgentDocLst; } }
    }
}