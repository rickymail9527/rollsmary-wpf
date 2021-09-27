using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class UserLst {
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
                var _repository = new ShareRepository();
                var _rt = new GetUsers_ByDept_ShareRt {
                    pDept = pDeptCd,
                    pStatus = string.Empty,
                    bLangCd = pLangCd,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = _repository.GetUsers_ByDept(_rt);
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

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetUserByRowIdResult GetUserByRowId(long pUserRid) {
            GetUserByRowIdResult _user = null;

            if (pUserRid > 0) {
                // 如果部門員工已經此員工，就不再去Call sp
                var _staff = __deptStaffLst.SelectMany(deptStaffLst => deptStaffLst.Value, (deptStaffLst, staff) => staff).FirstOrDefault(staff => staff.RowID == pUserRid);
                if (_staff != null) {
                    _user = new GetUserByRowIdResult {
                        RowID = _staff.RowID,
                        wChName = _staff.ChName,
                        wCName = _staff.wCName,
                        wDept = _staff.wDept,
                        wEname = _staff.Ename,
                        wPrivateTel = _staff.wPrivateTel,
                        wStatus = _staff.wStatus
                    };
                } else { // 如果沒有些員工，Call sp直接獲取此員工，不管wStatus狀態
                    var _repository = new ShareRepository();
                    var _rt = new GetUserByRowIdRt {
                        pUserRid = pUserRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = _repository.GetUserByRowId(_rt);
                    if (_rp?.wLst?.Length > 0) {
                        _user = _rp.wLst.FirstOrDefault();
                        if (__deptStaffLst.SelectMany(deptStaffLst => deptStaffLst.Value, (deptStaffLst, staff) => staff).FirstOrDefault(staff => staff.RowID == _user.RowID) == null) {
                            _staff = new GetUsers_ByDeptResult {
                                RowID = _user.RowID,
                                ChName = _user.wChName,
                                wCName = _user.wCName,
                                wDept = _user.wDept,
                                Ename = _user.wEname,
                                wPrivateTel = _user.wPrivateTel,
                                wStatus = _user.wStatus
                            };
                            if (!__deptStaffLst.Keys.Contains(_staff.wDept))
                                __deptStaffLst.Add(_staff.wDept, new List<GetUsers_ByDeptResult> { _staff });
                            else
                                __deptStaffLst[_staff.wDept].Add(_staff);
                        }
                    }
                }
            }

            return _user;
        }
    }
}
