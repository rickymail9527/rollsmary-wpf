using AcsFabric.Data.Helper;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class LoyalityRatingOptionRepository : OptionListRepository {
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc => {
                string[] sParam = param as string[];
                List<GetAgentTypeIdentityRtModel> actualParam = new List<GetAgentTypeIdentityRtModel>();
                if (param != null) {
                    foreach (var pa in sParam)
                        actualParam.Add(new GetAgentTypeIdentityRtModel() { wAgentCodeIn = pa });
                }
                string pXMLStr = Transform.ToXML<GetAgentTypeIdentityRtModel>(actualParam).InnerXml;
                var agentIdentityList = dc.GetAgentTypeIdentityLst(pXMLStr == null ? null : XElement.Parse(pXMLStr)).Select(r => r.wAgentIdentity).Distinct().ToList();
                bool isAgentIdentity = false, isShareIdentity = false;
                foreach (var identity in agentIdentityList) {
                    if (identity.IndexOf("agent", StringComparison.OrdinalIgnoreCase) >= 0) {
                        isAgentIdentity = true;
                        break;

                    } else if (identity.IndexOf("share", StringComparison.OrdinalIgnoreCase) >= 0) {
                        isShareIdentity = true;
                    }
                }

                if (isAgentIdentity) {
                    var repo = new LookupOptionRepository();
                    return repo.GenerateOptions(LookupType.LOYALITYRATING_AGENT);
                } else if (isShareIdentity) {
                    var repo = new LookupOptionRepository();
                    return repo.GenerateOptions(LookupType.LOYALITYRATING_SHARE);
                } else
                    return new List<OptionView>() { new OptionView { Key = "", Title = "" } };
            };
            return RetrieveRollsMaryData(logic);
        }
    }
}