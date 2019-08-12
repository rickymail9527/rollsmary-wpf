using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetRptBPlayConfirmSheetRt : BaseRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}