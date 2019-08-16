using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class FileTypeLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __clstAll = new List<Option>();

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

            __clstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __clstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __clstAll; } }
    }
}