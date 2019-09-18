using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
    /// <summary>
    /// 用於記錄Hit中的黑名單 
    /// </summary>
    public class BlackListMatchModel {
        /*string pLogType, string pAgentCodeIn,  long? pCustomerRID, string pCustName*/
        public string pLogType { get; set; }
        public string pAgentCodeIn { get; set; }
        public long? pCustomerRID { get; set; }
        public string pCustName { get; set; }
        public bool IsMatch { get; set; }
    }
}
