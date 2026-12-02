--exec sp_GetContentComponentData 'godavari-biorefineries-and-synthomer-partner-for-bio-based-monomers',1,1              
ALTER PROCEDURE [dbo].[sp_GetContentComponentData]                                                        
(              
    @pagename nvarchar(1000),              
    @LanguageID INT = NULL,              
    @GeographyID INT = NULL              
)              
AS              
BEGIN              
 SET NOCOUNT ON;              
 DECLARE @breadcrum NVARCHAR(MAX);              
 DECLARE @pageUrl NVARCHAR(MAX);              
 DECLARE @ContentId int              
 DECLARE @TemplateId int              
 declare @page_visits int             
              
 set @ContentId =(select cont_id from content where cont_pagename =@pagename and cont_status = 2)              
 set @TemplateId =(select Template_Master_ID from content where cont_id = @ContentId and cont_status = 2)              
 set @page_visits = (select page_visits from content where cont_id = @ContentId and cont_status = 2)           
              
 set @breadcrum = dbo.GetBreadcrumb(@ContentId);              
 set @pageUrl = dbo.GetCanonicalUrl(@ContentId);              
    /* =========================================================              
       🔹 1st RESULT SET → CONTENT DATA (WITH MEDIA)              
    ========================================================= */              
    SELECT              
        c.cont_id,c.cont_title,c.banner_title,cont_hmpg_title, c.cont_pagename, c.language_master_id,                                                        
        c.Geography_ID, c.cont_intro, c.cont_hmpg_intro, content,                                                       
        c.Masthead_image_Media_id, m1.file_path AS masthead_image_path,                                         
        c.Masthead_alt_text, c.Mobile_Masthead_image_Media_id,                                                        
        m2.file_path AS mobile_masthead_image_path,                                                  
        Template_Master_ID, @breadcrum as BreadcrumPath,                                                       
        c.Hmpg_thumbnail_Media_id, m3.file_path AS Hmpg_thumbnail,                                          
        c.Hmpg_thumbnail_alt_text, c.cont_window_title, c.cont_metadesc,                                        
        c.cont_metatag, @pageUrl as pageurl  ,page_schema,                
        (select page_schema from content where cont_id = 1 and  cont_status = 2) as home_schema,              
   dbo.GetCanonicalUrl(c.cont_parent_id) as parentLink ,cont_external_url,Cont_Publication,
   cont_displaydate   , cont_breadcrumb_title          
    FROM content c                                                        
                                                        
    LEFT JOIN media m1                                                         
        ON c.Masthead_image_Media_id = m1.id                                
    LEFT JOIN media m2                                                         
        ON c.Mobile_Masthead_image_Media_id = m2.id                                
    LEFT JOIN media m3                                                         
        ON c.Hmpg_thumbnail_Media_id = m3.id                                                
              
    WHERE              
        c.cont_id = @ContentID              
        AND c.cont_status = 2              
        AND (@LanguageID IS NULL OR c.language_master_id = @LanguageID)              
        AND (@GeographyID IS NULL OR c.Geography_ID = @GeographyID);              
              
              
              
    /* =========================================================              
       🔹 2nd RESULT SET → COMPONENT DATA (WITH MEDIA)              
    ========================================================= */              
              
   exec sp_GetComponentData  @ContentID, @LanguageID, @GeographyID              
              
  if(@TemplateId = 3)              
    Begin              
      exec Get_PressReleases_Articles_List @ContentID,12,1             
      exec Get_PressReleases_Articles_Years @ContentID             
        
      select ID,Tag_Name from Tag_master where status = 1        
 End           
       
 if(@TemplateId = 7)              
    Begin              
      exec Get_PressReleases_Articles_List @ContentID,12,1             
      exec Get_PressReleases_Articles_Years @ContentID             
        
      select ID,Tag_Name from Tag_master where status = 1        
    End          
      
 if(@TemplateId = 8)              
    Begin              
      exec Get_Sustainability_Reports_Articles_List @ContentID,10,1             
    End          
      
            
  if(@TemplateId = 4)              
    Begin              
      exec Get_Press_Release_Related_Articles_List  @ContentID              
    End              
                            
--if(@TemplateId = 11 )                                  
--    Begin                                  
--     exec Get_Section_List  @ContentID                       
--  exec Get_Section_Articles_List @ContentID                       
--End                      
              
              
          
--for pagevisits                                                                                              
if(@page_visits is null)                                                                       
 update content set page_visits=1 where cont_pagename=@pagename and cont_status=2                                                                                                                           
else                                                                            
 update content set page_visits=@page_visits+1 where cont_pagename=@pagename and cont_status=2                                                                                            
                                                                                                                                      
                                      
              
END 