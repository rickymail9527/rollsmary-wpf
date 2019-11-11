using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class SetChipTranMappingRt : BaseRt {

        [DataMember]
        public List<ChipTranMappingDtl> pData { get; set; }

    }
}