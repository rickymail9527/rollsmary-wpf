using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model {
    public class ViewCounterBalAuditDtlMessage :ModelBase{
        public string Type { get; set; }
        public string TranType { get; set; }
        public string CurrCode { get; set; }
        public DateTime PopDate { get; set; }
        public string Shift { get; set; }
    }
}
