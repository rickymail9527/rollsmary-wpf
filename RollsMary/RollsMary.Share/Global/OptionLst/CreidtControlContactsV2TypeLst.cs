using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreidtControlContactsV2TypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static CreidtControlContactsV2TypeLst() {
            //__lst.Add(new Option() { Key = "DATE", Title = Lang.txtDate });
            __lst.Add(new Option() { Key = "METTING", Title = Lang.txtMeeting });
            __lst.Add(new Option() { Key = "PHONE", Title = Lang.txtPhone });
            __lst.Add(new Option() { Key = "CEO", Title = Lang.txtCEO });
            __lst.Add(new Option() { Key = "CENTRAL", Title = Lang.global_btnCentralAuth });
            __lst.Add(new Option() { Key = "CEOCENTRAL", Title = Lang.txtCEO_CENTRAL });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll
        {
            get
            {
                if (__lst.Count > 0 && _lstAll.Count == 0)
                {
                    _lstAll.Add(new Option() { Key = "", Title = Lang.All });
                    _lstAll.AddRange(__lst);
                    
                }
                return _lstAll;
            }
        }
    }
}