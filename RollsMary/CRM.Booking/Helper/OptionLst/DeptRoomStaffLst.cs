using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class DeptRoomStaffLst {
        private static List<GetUsers_ByDeptResult> __staffLst = new List<GetUsers_ByDeptResult>();
        private static Dictionary<string, Option[]> __deptStaffLst = new Dictionary<string, Option[]>();

        public static ObservableCollection<Option> Get(params string[] pDeptLst) {
            if (pDeptLst?.Length > 0) {
                foreach (var deptCd in pDeptLst) {
                    if (!__deptStaffLst.ContainsKey(deptCd)) {
                        var _lst = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(deptCd, string.Empty, LoginInfo.wUsrSysLang);
                        var _opLst = _lst?.Select(item => new Option {
                            Key = item.RowID.ToString(),
                            KeyID = item.RowID,
                            IsEnabled = item.wStatus == "ACTIVE",
                            Title = $"{item.ChName}{(string.IsNullOrWhiteSpace(item.ChName) || string.IsNullOrWhiteSpace(item.Ename) ? string.Empty : "\n")}{item.Ename}",
                            wDescr = $"{item.ChName}{(string.IsNullOrWhiteSpace(item.ChName) || string.IsNullOrWhiteSpace(item.Ename) ? string.Empty : " - ")}{item.Ename}",
                        }).Where(item => !string.IsNullOrWhiteSpace(item.Title)).OrderBy(item => item.Title).ToArray();

                        if (_lst?.Count > 0)
                            __staffLst.AddRange(_lst);

                        if (_opLst?.Length > 0)
                            __deptStaffLst.Add(deptCd, _opLst);
                    }
                }

                var _staffLst = __deptStaffLst.Where(item => pDeptLst.Contains(item.Key)).SelectMany(item => item.Value, (staffLst, staff) => new Option { Key = staff.Key, KeyID = staff.KeyID, Title = staff.Title, wDescr = staff.wDescr, IsEnabled = staff.IsEnabled }).ToArray();
                if (_staffLst.Length > 0)
                    return new ObservableCollection<Option>(_staffLst);
            }

            return new ObservableCollection<Option>();
        }

        public static string GetUsrDept(long pUsrRID) {
            return __staffLst.FirstOrDefault(item => item.RowID == pUsrRID)?.wDept;
        }

        public static string GetUsrName(long pUsrRID) {
            return __staffLst.FirstOrDefault(item => item.RowID == pUsrRID)?.wCName;
        }

        public static string GetUsrTel(long pUsrRID) {
            return __staffLst.FirstOrDefault(item => item.RowID == pUsrRID)?.wPrivateTel;
        }

        public static void Clear() {
            __staffLst.Clear();
            __deptStaffLst.Clear();
        }
    }
}
