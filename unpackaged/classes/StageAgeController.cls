public class StageAgeController {

public Id objOppId{get;set;}


   public Integer getAge()
    {
       Integer age=0;
       Opportunity objOpp = [Select id,(select createddate from opportunityhistories order by createddate desc limit 1) from opportunity where id =:objOppId]; 
        age=objOpp.opportunityhistories[0].createddate.dategmt().daysBetween(datetime.now().dategmt());
        return age;
    }

}