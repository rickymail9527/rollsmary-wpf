using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class ERollTranRecordInsertXMLRp : BaseListRp {

        //[DataMember]
        //public string wMsg { get; set; }

        [DataMember]
        public long? wRollTranDtlRID { get; set; }

        [DataMember]
        public long? wRollTranRID { get; set; }

        [DataMember]
        public string wAgentMsg { get; set; }
    }
}