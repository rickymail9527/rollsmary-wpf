namespace RollsMary.Queue.Model {
    /// <summary>
    /// 用于Create Post Data與 Result再Post新的Data之間傳遞變量
    /// pSubMsg,pLineGrp,pCompNo, pCageCodeIn
    /// </summary>
    public class ApiCaliParamModel {
        public string pSubMsg { get; set; }

        public string pLineGrp { get; set; }

        public int pCompNo { get; set; }

        public string pCageCodeIn { get; set; }
    }
}
