using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class Add_ErrorLogRt : BaseListRt {
        [DataMember]
        public int pMainCompNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pFormID { get; set; }

        [DataMember]
        public string pError { get; set; }
    }
}
