using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPersonTravelDoc_ShareRt : BaseListRt
    {
        //[DataMember]
        //public int pPersonRID { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pIDType { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}
