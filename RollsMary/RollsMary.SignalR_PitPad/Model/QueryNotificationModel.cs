using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.SignalR;

namespace RollsMary.SignalR_PitPad.Model {
       
    public class QueryNotificationModel {
        public string wDBName{ get; set; }
        public string wTableName{ get; set; }
        public string wStatus{ get; set; }
        public string wType{ get; set; }
        public string wQueryName{ get; set; }
        public string wObserveCmd{ get; set; }
        public string wAnalyseCmd{ get; set; }
        public long wLastRowID{ get; set; }
        public string wNoticeID{ get; set; }
        public string wExtraCondition{ get; set; }
        public string ConnectionStr { get; set; }
        public string ConditionRowIDString { get; set; }
        public object LastValue { get; set; }
    }
}
