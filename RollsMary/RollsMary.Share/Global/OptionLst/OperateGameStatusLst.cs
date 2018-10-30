using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OperateGameStatusLst {
        public static List<Option> _lst = new List<Option>();

        static OperateGameStatusLst() {
            _lst.Add(new Option() { Key = "1", Title = Lang.txtStart });
            _lst.Add(new Option() { Key = "2", Title = Lang.txtStop });
            _lst.Add(new Option() { Key = "3", Title = Lang.global_btnCancel });
            _lst.Add(new Option() { Key = "4", Title = DbLang.wStatusOperateExit });
            _lst.Add(new Option() { Key = "5", Title = DbLang.wStatusOperateSettle });
        }

        public static List<Option> Options { get { return _lst; } }
    }
}