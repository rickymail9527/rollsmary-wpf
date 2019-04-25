using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LeveSetOptLst {
        private static List<Option> __clst = new List<Option>();
        private static List<Option> __clstAll = new List<Option>();

        public static List<Option> Options {
            get {
                List<mLevelSetModel> _lst = Func.Get_LevelSet("N", false);
                if (_lst.Count > 0 && __clst.Count == 0) {
                    foreach (mLevelSetModel item in _lst) {
                        __clst.Add(new Option() { Key = item.wAgentLevel.ToString(), Title = item.wCName });
                    }
                }
                return __clst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                List<mLevelSetModel> _lst = Func.Get_LevelSet("N", true);
                if (_lst.Count > 0 && __clstAll.Count == 0) {
                    foreach (mLevelSetModel item in _lst) {
                        __clstAll.Add(new Option() { Key = item.wAgentLevel.ToString(), Title = item.wCName });
                    }
                }
                return __clstAll;
            }
        }
    }
}