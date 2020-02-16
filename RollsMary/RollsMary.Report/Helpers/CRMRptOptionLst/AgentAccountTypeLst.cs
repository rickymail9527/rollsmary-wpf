using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class AgentAccountTypeLst : OptionLstBase {
        public AgentAccountTypeLst() {
            if (Options == null) {
                Options = new List<Option> {
                    new Option{Key="1",Title=Lang.global_txtAgentAccountType1 },
                    new Option{Key="2",Title=Lang.global_txtAgentAccountType2 },
                    new Option{Key="3",Title=Lang.global_txtAgentAccountType3 },
                    new Option{Key="4",Title=Lang.global_txtAgentAccountType4 },
                    new Option{Key="5",Title=Lang.global_txtAgentAccountType5 },
                    new Option{Key="6",Title=Lang.global_txtAgentAccountType6 },
                    new Option{Key="7",Title=Lang.global_txtAgentAccountType7 },
                    new Option{Key="S01",Title=Lang.global_txtAgentAccountType_S01 },
                    new Option{Key="S02",Title=Lang.global_txtAgentAccountType_S02 },
                    new Option{Key="A01",Title=Lang.global_txtAgentAccountType_A01 },
                    new Option{Key="A02",Title=Lang.global_txtAgentAccountType_A02 },
                    new Option{Key="A03",Title=Lang.global_txtAgentAccountType_A03 },
                    new Option{Key="A04",Title=Lang.global_txtAgentAccountType_A04 },
                    new Option{Key="N01",Title=Lang.global_txtAgentAccountType_N01 },
                    new Option{Key="G01",Title=Lang.global_txtAgentAccountType_G01 },
                    new Option{Key="G02",Title=Lang.global_txtAgentAccountType_G02 },
                    new Option{Key="G03",Title=Lang.global_txtAgentAccountType_G03 },
                    new Option{Key="G04",Title=Lang.global_txtAgentAccountType_G04 },
                    new Option{Key="G05",Title=Lang.global_txtAgentAccountType_G05 },
                    new Option{Key="N00",Title=Lang.global_txtAgentTypeNew },
                };
            }
        }
    }
}
