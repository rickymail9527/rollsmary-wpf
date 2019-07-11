using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Model {
    public class QueryListenerModel {
        public ENUM_QUERY_NAME QueryName { get; set; }
        public ENUM_QUERY_TYPE QueryType { get; set; }
    }
}
