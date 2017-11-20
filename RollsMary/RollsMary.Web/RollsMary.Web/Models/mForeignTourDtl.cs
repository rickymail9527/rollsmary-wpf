using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Web.Models {
    [DataContract]
    public class mForeignTourDtl {      
        [DataMember]
        public decimal wCapitalAmt { get; set; }
        [DataMember]
        public string wRemark { get; set; }       
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public string wCapitalType { get; set; }        
        [DataMember]
        public string wCustExtID { get; set; }
        [DataMember]
        public string wCustExtName { get; set; }
    }
}