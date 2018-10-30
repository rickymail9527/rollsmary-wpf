using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.OthersContext;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetGiftTranRedemptionCentreRt : BaseRt {
		
		[DataMember]
		public List<GetGiftTranRedemptionResult> pGiftTranRedemptionData { get; set; }
    }
}