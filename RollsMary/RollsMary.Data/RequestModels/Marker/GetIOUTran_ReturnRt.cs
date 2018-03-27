using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    /// <summary>
    /// 貸款管理-->還款記錄
    /// </summary>
    [DataContract]
    public class GetIOUTran_ReturnRt : BaseRt {

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}