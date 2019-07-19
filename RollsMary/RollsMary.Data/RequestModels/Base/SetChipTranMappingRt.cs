using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetChipTranMappingRt : BaseRt {

        [DataMember]
        public List<ChipTranMappingDtl> pData { get; set; }

    }
}
