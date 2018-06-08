using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    public class SetVoucherReviewStatusRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pIsReviewed { get; set; }

        [DataMember]
        public long pUpdateUserRid { get; set; }
    }
}
