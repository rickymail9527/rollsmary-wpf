using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class AgentExtIsMDCountLst {
        private static List<Option> _lst = new List<Option>();

        static AgentExtIsMDCountLst() {

            _lst.Add(new Option() { Key = "Y", Title = Lang.global_IsMDCount_Y });
            _lst.Add(new Option() { Key = "N", Title = Lang.global_IsMDCount_N });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
