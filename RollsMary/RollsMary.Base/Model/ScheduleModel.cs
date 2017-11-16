using DevExpress.XtraScheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Base.Model {
    public class ScheduleModel {


        public long RowID { get; set; }
        public DateTime wEndTime { get; set; }
        public DateTime wStartTime { get; set; }
        public string wTitle { get; set; }

        public IAppointmentLabel wLabel { get; set; }

        public string wStatus { get; set; }
    }
}
