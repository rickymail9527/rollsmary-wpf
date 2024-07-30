using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Text;
using System.Threading.Tasks;
using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;

namespace CRM.Share.Global.OptionLst {
    public static class GolfCourseList {
        private static GetGolfCourseListForShareRp __golfCourseRp;
        private static GetGolfCourseListForShareResult[] __golfCourseLst = null;
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearGolfCourseLst() {
            __golfCourseRp = null;
            __golfCourseLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetGolfCourseListForShareRp GetGolfCourseList() {
            if (__golfCourseRp == null) {
                var _shareRepository = new ShareRepository();
                __golfCourseRp = _shareRepository.GetGolfCourseList(new GetGolfCourseListForShareRt() { bIp = LoginInfo.wCurrentIp });
            }
            return __golfCourseRp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetGolfCourseLst(bool isIncludeTerminate = false) {
            if (__golfCourseLst?.Any() != true) {
                var _rp = GetGolfCourseList();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __golfCourseLst = _rp.wLst;
                }
                else {
                    __golfCourseLst = null;
                }
            }
            var _golfCourseLst = new ObservableCollection<Option>();
            if (__golfCourseLst?.Any() == true) {
                var _lst = __golfCourseLst?.Where(item => isIncludeTerminate || item.wStatus == 'A')?.ToArray();
                _golfCourseLst.AddRange(_lst?.Select(item => new Option {
                    Title = item.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName),
                    Key = item.RowID.ToString()
                }));
            }
            return _golfCourseLst;
        }
    }
}
