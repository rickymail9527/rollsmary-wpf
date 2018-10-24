using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreidtControlDtlStaus {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static CreidtControlDtlStaus() {
        

            __lst.Add(new Option() { Key = "ReceiveCall", Title = Lang.tReceiveCall });
            __lst.Add(new Option() { Key = "OtherPplReceiveCall", Title = Lang.tOtherPplReceiveCall });
            __lst.Add(new Option() { Key = "TEXTREPLAY", Title = Lang.txtTEXTREPLAY });
            __lst.Add(new Option() { Key = "NoReceiveCall", Title = Lang.tNoReceiveCall });
            __lst.Add(new Option() { Key = "CannotConnect", Title = Lang.tCannotConnect });
            __lst.Add(new Option() { Key = "ShutDown", Title = Lang.tShutDown });
            __lst.Add(new Option() { Key = "EmptyNo", Title = Lang.tEmptyNo });
            //__lst.Add(new Option() { Key = "ShutDown", Title = Lang.tShutDown });
            __lst.Add(new Option() { Key = "VoiceMessage", Title = Lang.txtVoiceMessage });
            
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