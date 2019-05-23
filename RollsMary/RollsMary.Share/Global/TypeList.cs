using System.Collections.Generic;

namespace RollsMary.Share.Global {

    public class TypeList {

        public static List<string> AgentHistory = new List<string>(new string[] {
            Constants.ViewModelCode.AGENT_SUMMARY,
            Constants.ViewModelCode.AGENTCRMDASHBOARD,
            Constants.ViewModelCode.AGENTSUMMARYMAIN
        });

        public static List<string> NavigateHistory = new List<string>(new string[] {
            Constants.ViewModelCode.MARKER_LST,
            Constants.ViewModelCode.COMPANYLST,
            Constants.ViewModelCode.AGENTLST,
            Constants.ViewModelCode.AGENTREMARKHISLST,
            Constants.ViewModelCode.DEVICELST,
            Constants.ViewModelCode.CURRENCY_RATE_LST });
    }
}