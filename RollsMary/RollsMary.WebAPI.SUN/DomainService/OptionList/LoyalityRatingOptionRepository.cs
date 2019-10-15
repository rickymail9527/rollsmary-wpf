using AcsFabric.Data.Helper;
using RollsMary.Share.Global.OptionLst;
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
                //if (agentIdentityList.Any(identity => string.Compare(identity, "agent", true) == 0)) {
                if (agentIdentityList.Any(identity => identity.ToLower().Contains("agent"))) {
                    return LoyaltyRatingOptLst.AgentOptions.Select(opt => new OptionView() { Key = opt.Key, Title = opt.Title }).ToList();
                    //} else if (agentIdentityList.Any(identity => string.Compare(identity, "share", true) == 0)) {
                } else if (agentIdentityList.Any(identity => identity.ToLower().Contains("share"))) {
                    return LoyaltyRatingOptLst.ShareOptions.Select(opt => new OptionView() { Key = opt.Key, Title = opt.Title }).ToList();
                } else
                    return  new List<OptionView>() { new OptionView { Key = "", Title = "" } };
            };
            return RetrieveData(logic);
        }
    }
}