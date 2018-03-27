using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class GetUsersByDept {
        private static Dictionary<string, List<GetUsers_ByDeptResult>> __deptStaffLst = new Dictionary<string, List<GetUsers_ByDeptResult>>();
        // 清空緩存部門員工，重新Get db數據
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearDeptUsers() {
            __deptStaffLst.Clear();
        }

        // 線程同步，防止同時多次同一部門Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<GetUsers_ByDeptResult> GetUsers_ByDept(string pDeptCd, string pStatus, string pLangCd) {
            pDeptCd = string.IsNullOrWhiteSpace(pDeptCd) ? string.Empty : pDeptCd;

            if (!__deptStaffLst.Keys.Contains(pDeptCd)) {
                var _shareRepository = new ShareRepository();
                var _rp = _shareRepository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = pDeptCd, pStatus = pStatus, bLangCd = pLangCd, bIp = LoginInfo.wCurrentIp });
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    // 如果是返回所有部門同事，添加一條全部同事的記錄
                    if (string.IsNullOrWhiteSpace(pDeptCd)) {
                        __deptStaffLst.Remove(pDeptCd);
                        __deptStaffLst.Add(pDeptCd, _rp.wLst.ToList());
                    }

                    // 當pDeptCd = NULL 時，返回所有部門同事，此處應分組
                    foreach (var group in _rp.wLst.Foreach(item => item.wDept = item.wDept ?? string.Empty).GroupBy(item => item.wDept)) {
                        // 刪除舊數據后再添加新數據
                        __deptStaffLst.Remove(group.Key);
                        __deptStaffLst.Add(group.Key, group.ToList());
                    }
                }
            }

            return (__deptStaffLst.FirstOrDefault(item => item.Key == pDeptCd).Value ?? new List<GetUsers_ByDeptResult>()).Where(item => string.IsNullOrWhiteSpace(pStatus) || item.wStatus == pStatus).ToList();
        }
    }
}
