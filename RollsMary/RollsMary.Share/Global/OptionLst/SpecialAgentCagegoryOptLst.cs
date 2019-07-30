using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SpecialAgentCagegoryOptLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static SpecialAgentCagegoryOptLst() {
            _list.Add(new Option() { Key = "SPECIAL_OPERATE_BPLAY_ACC", Title = Lang.txtSpecialAgentCagegoryTypeSPECIAL_OPERATE_BPLAY_ACC });

        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }
}