using System.Collections.Generic;

namespace FaceProcess.Share.Models {

    public class GetAllPersonsResultModel : BaseResultModel {
        public List<PersonIdentity> person_list { get; set; }
    }
}