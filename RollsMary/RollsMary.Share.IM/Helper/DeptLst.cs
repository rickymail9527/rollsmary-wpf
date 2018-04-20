using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Share.IM.Helper {
    public sealed class DeptLst {
        private static IReadOnlyDictionary<string, string> __deptColorLst;
        private static string __defaultColor = "#FFBEE2F8";

        static DeptLst() {
            var _lst = new Dictionary<string, string>() {
                { "CS",    "#FF9D61A9" },
                { "MD",    "#FFF5A623" },
                { "VIP",   "#FFB5A77E" },
                { "VIP-R", "#FFB5A77E" }
            };

            __deptColorLst = new ReadOnlyDictionary<string, string>(_lst);
        }

        public static string GetDeptColor(string pDept_CRMCd) {
            var _colorStr = string.Empty;
            __deptColorLst.TryGetValue(pDept_CRMCd?.ToUpper() ?? string.Empty, out _colorStr);

            return string.IsNullOrWhiteSpace(_colorStr) ? __defaultColor : _colorStr;
        }

        public static string SupportDept(string pDept_CRMCd) {
            return __deptColorLst.Keys.FirstOrDefault(dept => dept == pDept_CRMCd) == null ? "MD" : pDept_CRMCd;
        }
    }
}
