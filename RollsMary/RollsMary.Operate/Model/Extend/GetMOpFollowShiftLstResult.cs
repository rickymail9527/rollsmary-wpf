using System;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetMOpFollowShiftLstResult {
        public DateTime wStartDateTime {
            get {
                return new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day, wStartTime.Hours, wStartTime.Minutes, 0);
            }
        }

        public DateTime wEndDateTime {
            get {
                return new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day, wEndTime.Hours, wEndTime.Minutes, 0);
            }
        }
    }
}
