using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetDataWithStoredProcedureRt : BaseSMSRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}