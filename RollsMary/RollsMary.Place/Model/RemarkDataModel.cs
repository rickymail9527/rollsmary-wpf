using RollsMary.Share.Models;

namespace RollsMary.Place.Model {
    public class RemarkDataModel : ModelBase {
        public string pType { get; set; }

        //Task #38387 場面app修改ver3_場面管理->客人詳細 增加Ipad本金備註和Ipad離枱備註
        public string pInputType { get; set; }


        public long pCustWinLossRID { get; set; }

        //Task #38387 場面app修改ver3_場面管理->客人詳細 增加Ipad本金備註和Ipad離枱備註
        public string pCapitalPrefix { get; set; }
    }
}
