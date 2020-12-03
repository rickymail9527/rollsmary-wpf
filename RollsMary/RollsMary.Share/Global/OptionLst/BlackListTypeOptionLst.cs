using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BlackListTypeOptionLst {
        public static List<Option> Options {
            get {
                List<Option> _lst = new List<Option>();
                _lst.Add(new Option() { Key = "DICJ", Title = Lang.IsDICJBlackList });
                _lst.Add(new Option() { Key = "COMP", Title = Lang.IsCompBlackList });
                _lst.Add(new Option() { Key = "GROUP", Title = Lang.IsGroupBlackList });
                _lst.Add(new Option() { Key = "EMPLOYEE", Title = Lang.IsEmployeeBlackList });
                return _lst;
            }
        }
        public static List<Option> OptionsAll {
            get {
                List<Option> _lstAll = new List<Option>();
                _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                _lstAll.Add(new Option() { Key = "DICJ", Title = Lang.IsDICJBlackList });
                _lstAll.Add(new Option() { Key = "COMP", Title = Lang.IsCompBlackList });
                _lstAll.Add(new Option() { Key = "GROUP", Title = Lang.IsGroupBlackList });
                _lstAll.Add(new Option() { Key = "EMPLOYEE", Title = Lang.IsEmployeeBlackList });
                return _lstAll;
            }
        }
    }
}