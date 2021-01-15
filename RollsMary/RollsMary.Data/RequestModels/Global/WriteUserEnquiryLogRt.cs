using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class WriteUserEnquiryLogRt : BaseRt {

        [DataMember]
        public string pRecordType { get; set; }

        [DataMember]
        public string pComputerName { get; set; }

        [DataMember]
        public string pMacAddress { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pPage { get; set; }

        [DataMember]
        public string pPageName { get; set; }

        [DataMember]
        public string pAction { get; set; }

        [DataMember]
        public string pImgType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public long? pUserRID { get; set; }

        [DataMember]
        public string pActionDesc { get; set; }
    }
}