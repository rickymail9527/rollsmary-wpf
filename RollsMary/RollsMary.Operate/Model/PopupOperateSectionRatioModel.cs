using RollsMary.Operate.OperateDbService;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Operate.Model {
    public class PopupOperateSectionRatioModel : ModelBase {

        public List<GetOperateTranCompLstResult> pOperateTranCompLst { get; set; }


        public GetOperateTranDtlResult pGetOperateTranDtlLst { get; set; }

        /// <summary>
        /// 判斷是否場內,true:場內;false:場外;
        /// 場內:  wHavePlaceStaff = 1  &&  eOperateTrandtl.wIsMainIntroduce = 'Y'
        /// </summary>
        public bool pIsHavePlaceStaff { get; set; }

        //用於判斷是否是黑色的場地(0)，黑色的場地WinLoss<0的時候，Rolling可以為0，新玩法來的，用現金交易交收
        public int pHaveStaff { get; set; }
    }
}
