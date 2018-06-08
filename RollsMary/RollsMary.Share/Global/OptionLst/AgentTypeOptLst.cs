using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentTypeOptLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "AUTH", Title = Lang.wAuthoize });// txtTransferCard
            __lst.Add(new Option() { Key = "GAMBLERS", Title = Lang.txtPlayer });
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.txtShareholder });
            __lst.Add(new Option() { Key = "SEC_SHARE", Title = Lang.global_txtShareS2 });
            __lst.Add(new Option() { Key = "CREDIT_GAMBLERS", Title = Lang.txtCreditPlayer });
            __lst.Add(new Option() { Key = "CREDIT_AGENT", Title = Lang.txtCreditAgent });
            __lst.Add(new Option() { Key = "SEC_GAMBLERS", Title = Lang.txtSecoundlineplayer });
            __lst.Add(new Option() { Key = "SEC_AGENT", Title = Lang.txtSecoundlineAgent });
            __lst.Add(new Option() { Key = "SEC_CREDIT_GAMBLERS", Title = Lang.txtSecoundlineCreditplayer });
            __lst.Add(new Option() { Key = "SEC_CREDIT_AGENT", Title = Lang.txtSecoundlineCreditAgent });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> PlaceOptions {
            get {
                List<Option> _rtn = new List<Option>();

                if (SysInfo.mLookup.Count > 0) {
                    _rtn.AddRange(SysInfo.mLookup.Where(w => w.wType == "AGENTTYPE" && w.wCode != "ALL").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
                }

                return _rtn;
            }
        }

        public static List<Option> AgentTypeV2Options {
            get {
                List<Option> _rtn = new List<Option>();

                if (SysInfo.mLookup.Count > 0) {
                    _rtn.AddRange(SysInfo.mLookup.Where(w => w.wType == "AGENTTYPE").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
                }

                return _rtn;
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}