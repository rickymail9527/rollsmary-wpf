using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCentroidPersonCheckHTMLRp : BaseRp {
        [DataMember]
        public string wHTML { get; set; }
    }
}
