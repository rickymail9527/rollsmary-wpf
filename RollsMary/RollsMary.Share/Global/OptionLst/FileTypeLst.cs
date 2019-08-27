using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class FileTypeLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __clstAll = new List<Option>();

        private static List<Option> __AgentSummaryDocLst = new List<Option>();

        static FileTypeLst() {
            __lst.Add(new Option() { Key = FileType.APPLICATION.ToString(), Title = Lang.txtUploadAppForm });
            __lst.Add(new Option() { Key = FileType.ID.ToString(), Title = Lang.wIDType_ID });
            __lst.Add(new Option() { Key = FileType.PASSPORT.ToString(), Title = Lang.wIDType_Passport });
            __lst.Add(new Option() { Key = FileType.PHOTO.ToString(), Title = Lang.wPhoto });
            __lst.Add(new Option() { Key = FileType.WeChat.ToString(), Title = Lang.txtWeChatQR });
            __lst.Add(new Option() { Key = FileType.SIGNATURE.ToString(), Title = Lang.txtSignature });
            __lst.Add(new Option() { Key = FileType.OTHER.ToString(), Title = Lang.txtOther });
            __lst.Add(new Option() { Key = FileType.RECORD.ToString(), Title = Lang.txtRecord });
            __lst.Add(new Option() { Key = FileType.MD_AGENT_DOC.ToString(), Title = Lang.txtMDAgentDocument });
            __lst.Add(new Option() { Key = FileType.MD_CONTRACT.ToString(), Title = Lang.txtMD_CONTRACT });
            __lst.Add(new Option() { Key = FileType.MD_PROMISSORY_DOC.ToString(), Title = Lang.txtMD_PROMISSORY_DOC });
            __lst.Add(new Option() { Key = FileType.MD_CHEQUE_DOC.ToString(), Title = Lang.txtMD_CHEQUE_DOC });
            __lst.Add(new Option() { Key = FileType.MD_PROMISSORY.ToString(), Title = Lang.txtMD_PROMISSORY });
            __lst.Add(new Option() { Key = FileType.MD_CHEQUE.ToString(), Title = Lang.txtMD_CHEQUE });

            __AgentSummaryDocLst.Add(new Option() { Key = "", Title = Lang.txtAll });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.APPLICATION.ToString(), Title = Lang.txtUploadAppForm });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.ID.ToString(), Title = Lang.wIDType_ID });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.PASSPORT.ToString(), Title = Lang.wIDType_Passport });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.PHOTO.ToString(), Title = Lang.wPhoto });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.WeChat.ToString(), Title = Lang.txtWeChatQR });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.SIGNATURE.ToString(), Title = Lang.txtSignature });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.OTHER.ToString(), Title = Lang.txtOther });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.RECORD.ToString(), Title = Lang.txtRecord });
            __AgentSummaryDocLst.Add(new Option() { Key = FileType.MD_AGENT_DOC.ToString(), Title = Lang.txtMDAgentDocument });

            __clstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __clstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __clstAll; } }

        public static List<Option> AgentSummaryDocOptions { get { return __AgentSummaryDocLst; } }
    }
}