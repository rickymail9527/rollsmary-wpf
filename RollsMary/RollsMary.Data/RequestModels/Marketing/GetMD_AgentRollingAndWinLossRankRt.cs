using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetMD_AgentRollingAndWinLossRankRt : BaseListRt {
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        /// <summary>
        ///  Rolling, WinLoss  轉碼和輸贏數
        /// </summary>
        [DataMember]
        public string pDataTye { get; set; }

        [DataMember]
        public char? pIsWin { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long? pTeamRID { get; set; }
    }
}