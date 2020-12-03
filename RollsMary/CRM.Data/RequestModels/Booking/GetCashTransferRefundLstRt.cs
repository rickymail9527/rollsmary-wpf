using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferRefundLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pInAgentCodeIn { get; set; }

        [DataMember]
        public string pOutAgentCodeIn { get; set; }



        [DataMember]
        public DateTime? pCrtFmDate { get; set; }

        [DataMember]
        public DateTime? pCrtToDate { get; set; }




        [DataMember]
        public string pCashTransferRefNo { get; set; }


        [DataMember]
        public DateTime? pTransferFmDate { get; set; }

        [DataMember]
        public DateTime? pTransferToDate { get; set; }



        [DataMember]
        public string pStatus { get; set; }


    }
}
