using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionAllotmentHotelSubRt : BaseRt {
       
        [DataMember]
        public SetAllotmentHotelResult pAllotmentHotelResult { get; set; }

        [DataMember]
        public List<SetAllotmentHotelDtlResult> pAllotmentHotelDtlResults { get; set; }        
    }
}