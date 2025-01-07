using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Model {
    public class ProcessTokenModel {
        public string ProcessToken { get; set; }
        public DateTimeOffset DBSysDateTime { get; set; }
    }

    public class PayloadData {
        public string iss { get; set; }
        public string sub { get; set; }
        public long iat { get; set; }
        public long exp { get; set; }
        public DateTimeOffset AlertDayBeforeExpiration { get; set; }

    }
}
