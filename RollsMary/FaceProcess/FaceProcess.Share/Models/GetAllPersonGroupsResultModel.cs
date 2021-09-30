using System.Collections.Generic;

namespace FaceProcess.Share.Models {

    public class GetAllPersonGroupsResultModel : BaseResultModel {
        public List<string> person_group_list { get; set; }
    }
}