using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetUpdateInstantConfirmPrintOutRt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pSettleTranNo { get; set; }

        [DataMember]
        public long? pUpdBy { get; set;}

        
    }
}