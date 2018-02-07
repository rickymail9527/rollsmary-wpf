using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Base {
    public class GetChipTran_Base_ByGuidRt : GetByRowIdRt_Base {
        [DataMember]
        public string pGuid { get; set; }
    }
}
