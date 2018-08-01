using RollsMary.Data.DataContext.OperateContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class SetOperateTranSMSRt : BaseListRt {

        [DataMember]
        public List<GetOperateSMSResult> pData { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public DateTime? pUpdDt { get; set; }
    }
}