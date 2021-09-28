using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    public class GetUniqueIDRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pTableName { get; set; }

        [DataMember]
        public int pNoOfRecord { get; set; }
    }
}
