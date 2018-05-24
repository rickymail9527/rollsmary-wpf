using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentInterestCalcRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public DateTime? credit_date { get; set; }
        [DataMember]
        public DateTime? return_date { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public decimal credit_amount { get; set; }

        public SUN_AgentInterestCalcRt()
        {
            this.credit_date = DateTime.MinValue;
            this.return_date = DateTime.MinValue;
        }
    }
}