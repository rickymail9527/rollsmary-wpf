using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTran_BySIOURefNoRt : BaseListRt {

        [DataMember]
        public string pSPIOURefNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}