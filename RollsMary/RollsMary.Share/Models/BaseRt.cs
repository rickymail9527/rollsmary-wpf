using System.Runtime.Serialization;

namespace RollsMary.Share.Models {

    [DataContract]
    public abstract class BaseRt {

        public BaseRt() {
            if (Global.Variable.bIsTracing)
                bTraceID = Global.Variable.TraceID;

            bIp = Utils.GetLocalIPAddress();

            //var host = System.Net.Dns.GetHostEntry(System.Net.Dns.GetHostName());
            //foreach (var ip in host.AddressList) {
            //    if (ip.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork) {
            //        bIp = ip.ToString();
            //    }
            //}

            bClientRtDt = Utils.Now.ToString(Global.Constants.ConstantString.STR_DATETIME_LONG);
        }

        /// <summary>
        /// Format
        /// Computer Name _ GUID (Varchar30)
        /// </summary>
        [DataMember]
        public string bTraceID { get; set; }


        [DataMember]
        public int? bMainCompNo { get; set; }

        [DataMember]
        public string bMainCageCodeIn { get; set; }

        [DataMember]
        public string bMainCounter { get; set; }

        [DataMember]
        public string bCageCodeIn { get; set; }

        [DataMember]
        public string bCounter { get; set; }

        [DataMember]
        public string bUsrId { get; set; }

        [DataMember]
        public string bToken { get; set; }

        [DataMember]
        public string bIp { get; set; }

        /// <summary>
        /// Deplay time(milliSencods)
        /// </summary>
        [DataMember]
        public int bDelayTime { get; set; }

        [DataMember]
        public char? bActionType { get; set; }

        [DataMember]
        public string bNonceToken { get; set; }

        [DataMember]
        public string bUserLineGrp { get; set; }

        [DataMember]
        public string bFromIPadUserId { get; set; }
        /// <summary>
        /// 營運是否用New Db Flow
        /// IS_OPERATE_NEW_DB_FLOW 
        /// </summary>

        [DataMember]
        public bool bIsOperateNewDbFlow { get; set; }

        /// <summary>
        /// Client Request Datetime, to know the time taken from wpf client to wcf iis
        /// using string to avoid cross timezone bug
        /// </summary>
        [DataMember]
        public string bClientRtDt { get; set; }

        /// <summary>
        /// RollsMary 3.5
        /// Used to identify offline mode
        /// </summary>
        [DataMember]
        public bool bIsOffline { get; set; }

        /// <summary>
        /// RollsMary 3.5
        /// Used to pass offline tran RID
        /// </summary>
        [DataMember]
        public long? bOfflineTranRID { get; set; }

        /// <summary>
        /// RollsMary 3.5
        /// Used to pass offline tran sequence
        /// </summary>
        [DataMember]
        public int? bOfflineTranMaxSeq { get; set; }
    }
}