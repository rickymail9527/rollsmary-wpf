using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentIdentityDetailLst {
        private static List<Option> __lst = new List<Option>();

        static AgentIdentityDetailLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "", Title = Lang.txtCreditAgent });
            __lst.Add(new Option() { Key = "", Title = Lang.txtSecoundlineAgent });
            __lst.Add(new Option() { Key = "", Title = Lang.txtSecoundlineCreditAgent });
            __lst.Add(new Option() { Key = "", Title = Lang.txtPlayer });
            __lst.Add(new Option() { Key = "", Title = Lang.txtCreditPlayer });
            __lst.Add(new Option() { Key = "", Title = Lang.txtSecoundlineplayer });
            __lst.Add(new Option() { Key = "", Title = Lang.txtSecoundlineCreditplayer });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
