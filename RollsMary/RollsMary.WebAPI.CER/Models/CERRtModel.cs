using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.CER.Models
{
    public class CustBuyChipRt : WsMsg
    {
        public string license_key { get; set; }

        public int comp_no { get; set; }
        public string customer_id { get; set; }
        public string cust_cname { get; set; }
        public decimal amount { get; set; }

        public CustBuyChipRt()
        {
            this.Reset();
        }
        public override void Reset()
        {
            base.Reset();
        }
    }


    [DataContract]
    public class SetProcessCustExternalRollRt : BaseRt
    {

        [DataMember]
        public List<SetProcessCustExternalRollModel> wLst { get; set; }

    }

}