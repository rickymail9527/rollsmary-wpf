using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpTableKeyModel : OpKeyModel {

        [DataMember]
        public string wTableName { get; set; }
    }
}
