using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class SetChipTranDtlTelebetRt : BaseRt {

        [DataMember]
        public List<GetChipTranDtlTelebetResult> pData { get; set; }
        
    }
}