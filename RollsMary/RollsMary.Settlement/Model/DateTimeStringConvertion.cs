using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Settlement.Model {
    public static class DateTimeStringConvertion {
        //public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";//直接用ConstantString.STR_DATETIME

        public static string DateTimeToString(DateTime? pDateTime) {
            return (pDateTime == null) ? "" : ((DateTime)pDateTime).ToString(ConstantString.STR_DATETIME);
        }

        public static DateTime? StringToDateTime(string pDateTimeStr) {
            DateTime _d;
            bool _s = DateTime.TryParseExact(pDateTimeStr, ConstantString.STR_DATETIME, null, System.Globalization.DateTimeStyles.None, out _d);
            return _s ? _d : (DateTime?)null;
        }
    }
}
