using System;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    public class OP_GetSysTable_ByItemCodeRt : BaseListRt
    {
        [DataMember]
        public string pItemCode { get; set; }
    }
}
