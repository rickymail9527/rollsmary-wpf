using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class DayIssueInterestLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static DayIssueInterestLst() {
            string _tmp = SysTableItemCode.SET_INTEREST_DATE.ToString();
            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals(_tmp));
            string _tmpSys = String.Empty;
            if (_item != null) _tmpSys += _item.wValue;

            string[] _split = _tmpSys.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries).ToArray();
            foreach (string _t in _split) {
                __lst.Add(new Option() { Key = _t, Title = _t });
            }

            __lstAll.Add(new Option() { Key = String.Empty, Title = String.Empty });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}