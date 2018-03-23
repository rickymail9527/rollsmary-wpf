using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.OpAPI.Models
{
    public class ApiOPAPIRtModels
    {
    }


    [DataContract]
    public abstract class BaseListRt : BaseRt
    {

        /// <summary>
        /// 排序方式
        /// </summary>
        [DataMember]
        public string bSort { get; set; }

        /// <summary>
        /// 分頁的頁碼
        /// </summary>
        private int _bPageNum;

        [DataMember]
        public int bPageNum { get { return _bPageNum == 0 ? 1 : _bPageNum; } set { _bPageNum = value; } }

        /// <summary>
        /// 分頁中一頁的行數
        /// </summary>
        private int _bPageSize;

        [DataMember]
        public int bPageSize { get { return _bPageSize == 0 ? 20 : _bPageSize; } set { _bPageSize = value; } }

        /// <summary>
        /// zh-cn, zh-hk, en
        /// </summary>
        [DataMember]
        public string bLangCd { get; set; }

        public BaseListRt()
        {
            bSort = SortType.DEFAULT.ToString();
            bPageNum = 0;
            bPageSize = 0;
        }
    }


    public class GetAgentByCodeRt : BaseListRt
    {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }


    [DataContract]
    public class OPAPI_GetOpsCustBlackListInfoRt : BaseRt
    {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AgentCode { get; set; }
        [DataMember]
        public string CustName { get; set; }


    }


    [DataContract]
    public class OP_GetValue_ByTableCodeKeyListRt : BaseRt
    {
        [DataMember]
        public List<OpTableCodeKeyModel> pOpTableKeyList { get; set; }
    }




}