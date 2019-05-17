using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_Count_WithSameRefNoRp :BaseRp{
        [DataMember]
        public int wRecordCount;
    }
}