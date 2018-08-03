using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MonthlyIntStatusLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static MonthlyIntStatusLst() {
            _list.Add(new Option() { Key = MonthlyInterestStatus.I.ToString(), Title = Lang.wStatusI_MonthlyInterest });
            _list.Add(new Option() { Key = MonthlyInterestStatus.A.ToString(), Title = Lang.wStatusA_NoInterest });
            _list.Add(new Option() { Key = MonthlyInterestStatus.S.ToString(), Title = Lang.wStatus_S_InterestDist });
            _list.Add(new Option() { Key = MonthlyInterestStatus.P.ToString(), Title = Lang.wStatus_P_InterestDist });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }

        public static List<Option> OptionsWithT {
            get {
                if (_list.Count > 0 && _listAll.Count == 0) {
                    _listAll.AddRange(_list);
                    _listAll.Add(new Option() { Key = MonthlyInterestStatus.T.ToString(), Title = Lang.wStatus_T_InterestCancel });
                }
                return _listAll;
            }
        }
    }
}