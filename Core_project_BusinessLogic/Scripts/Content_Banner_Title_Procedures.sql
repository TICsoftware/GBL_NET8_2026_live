/*
    Banner Title (banner_title nvarchar(1000))
    Adds the column where missing, then updates add, edit, reprocess, and republish procedures.
*/
IF COL_LENGTH('dbo.content', 'banner_title') IS NULL
    ALTER TABLE dbo.content ADD banner_title nvarchar(1000) NULL;
IF COL_LENGTH('dbo.content_reprocess', 'banner_title') IS NULL
    ALTER TABLE dbo.content_reprocess ADD banner_title nvarchar(1000) NULL;
IF COL_LENGTH('dbo.content_history', 'banner_title') IS NULL
    ALTER TABLE dbo.content_history ADD banner_title nvarchar(1000) NULL;
IF COL_LENGTH('dbo.content_preview', 'banner_title') IS NULL
    ALTER TABLE dbo.content_preview ADD banner_title nvarchar(1000) NULL;
GO

             
ALTER PROCEDURE [dbo].[Content_Insert]                     
(                     
@title nvarchar(1000),                   
@parent_id int,                   
@Template_Master_ID int=null,                   
@Content_Type_ID int=null,                    
@Template_Type_ID int = null,            
@hmpg_title nvarchar(300)=null,                    
@intro nvarchar(MAX)=null,                    
@hmpg_intro nvarchar(4000)=null,                    
@content nvarchar(MAX),                  
@pagename nvarchar(120),                   
@displaydate datetime=null,                   
@window_title nvarchar(300),                                        
@sequence int=null,                           
@external_url nvarchar(350)=null,                  
@IsExternal int = NULL,                                        
@metatag nvarchar(500)=null,                     
@metadesc nvarchar(500)=null,     
@page_schema nvarchar(max)=null,     
@metaexpiry datetime=null,                    
@status int=null,                     
@language_master_id int,                    
@lang_groupid int,                   
@Geography_ID int=null,                    
@ByLine nvarchar(150)=null,                   
@Publication nvarchar(150)=null,                    
@top_icon int=null,                                         
@isSearch bit=null,                  
@search_url nvarchar(500) =null,                                 
@breadcrumb_title nvarchar(1000) =null,
@banner_title nvarchar(1000) = null,                    
@business_id int=null ,                  
@Hmpg_thumbnail_Media_id int=null,                
@Hmpg_thumbnail_alt_text nvarchar(300) =null,                
@Small_icon_Media_id int =null,                
@Small_icon_alt_text nvarchar(300) = null,                
@Masthead_image_Media_id int = null,                
@Mobile_Masthead_image_Media_id int =null,                
@Masthead_alt_text nvarchar(300) =null,                
@Background_image_Media_id int = null,                
@Background_alt_text nvarchar(300) =null,                
@Attach_file_Media_id int = null,                
@userid int=null ,  
@cont_section_tagid nvarchar(100)=null,  
@tag_master_selected_id nvarchar(100)=null              
)                                        
                            
AS                                        
                            
BEGIN                                       
                  
 declare @result int ,@cont_id int                     
 SET NOCOUNT ON;                                     
                            
 set @result=1                                   
 if @language_master_id = 0                             
 begin                            
  set @language_master_id=1                            
 end                    
                   
                   
                            
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                    
 begin              
 set @result=0                     
 end              
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)                
 begin              
 set @result=1                
 end              
 else              
 begin                                        
          
insert into content (cont_title,cont_parent_id,Template_Master_ID,Content_Type_ID,Template_Type_ID,cont_hmpg_title,          
cont_intro, cont_hmpg_intro , [content], cont_pagename, cont_displaydate, cont_window_title,cont_sequence,          
cont_external_url,cont_IsExternal, cont_top_icon, cont_metatag,cont_metadesc, cont_metaexpiry, cont_status,          
cont_createuserid , cont_createdate, language_master_id, cont_lang_groupid,Geography_ID, cont_ByLine,         
Cont_publication, isSearch, cont_search_url,cont_breadcrumb_title,banner_title,business_id, Hmpg_thumbnail_Media_id,           
Hmpg_thumbnail_alt_text, Small_icon_Media_id, Small_icon_alt_text, Masthead_image_Media_id,          
Mobile_Masthead_image_Media_id, Masthead_alt_text, Background_image_Media_id,Background_alt_text,  
Attach_file_Media_id,page_schema, cont_section_tagid, tag_master_selected_id)              
values           
 (@title,  @parent_id,  @Template_Master_ID, @Content_Type_ID,  @Template_Type_ID,   @hmpg_title,  @intro,   @hmpg_intro,            
   @content,  @pagename ,  @displaydate,     @window_title,    @sequence,   @external_url,  @IsExternal,  @top_icon,            
   @metatag,  @metadesc,   @metaexpiry,    @status,  @userid,   getdate() , @language_master_id, @lang_groupid, @Geography_ID,@ByLine,           
   @publication,   @isSearch,  @search_url,@breadcrumb_title,@banner_title,  @business_id , @Hmpg_thumbnail_Media_id ,  @Hmpg_thumbnail_alt_text,            
   @Small_icon_Media_id,   @Small_icon_alt_text,    @Masthead_image_Media_id,   @Mobile_Masthead_image_Media_id,            
    @Masthead_alt_text,   @Background_image_Media_id,   @Background_alt_text,        
 @Attach_file_Media_id ,@page_schema,@cont_section_tagid,@tag_master_selected_id )           
                                    
   set @cont_id=@@IDENTITY          
             
  if(@language_master_id =1)                      
  begin                        
   update content set cont_lang_groupid=@cont_Id where cont_id=@cont_Id                     
  end                     
          
  set @result=2                       
 end                  
                
 select @result as result, @cont_id as cont_id                                 
                            
END                                         
                            
                            

GO


    
    
      
                    
                    
ALTER PROCEDURE [dbo].[Content_Update]                       
(                        
@cont_Id int,              
@title nvarchar(1000),                     
@parent_id int,                     
@Template_Master_ID int=null,                     
@Content_Type_ID int=null,                      
@Template_Type_ID int = null,              
@hmpg_title nvarchar(300)=null,                      
@intro nvarchar(MAX)=null,                      
@hmpg_intro nvarchar(4000)=null,                      
@content nvarchar(MAX),                    
@pagename nvarchar(120),                     
@displaydate datetime=null,                     
@window_title nvarchar(300),                                          
@sequence int=null,                             
@external_url nvarchar(350)=null,                    
@IsExternal int = NULL,                                          
@metatag nvarchar(500)=null,                       
@metadesc nvarchar(500)=null,      
@page_schema nvarchar(max)=null,    
@metaexpiry datetime=null,                      
@status int=null,                       
@language_master_id int,                      
@lang_groupid int,                     
@Geography_ID int=null,                      
@ByLine nvarchar(150)=null,                     
@Publication nvarchar(150)=null,                      
@top_icon int=null,                                           
@isSearch bit=null,                    
@search_url nvarchar(500) =null,                                   
@breadcrumb_title nvarchar(1000) =null,
@banner_title nvarchar(1000) = null,                      
@business_id int=null ,                    
@Hmpg_thumbnail_Media_id int=null,                  
@Hmpg_thumbnail_alt_text nvarchar(300) =null,                  
@Small_icon_Media_id int =null,                  
@Small_icon_alt_text nvarchar(300) = null,                  
@Masthead_image_Media_id int = null,                  
@Mobile_Masthead_image_Media_id int =null,                  
@Masthead_alt_text nvarchar(300) =null,                  
@Background_image_Media_id int = null,                  
@Background_alt_text nvarchar(300) =null,                  
@Attach_file_Media_id int = null,                  
@userid int=null  ,  
@cont_section_tagid nvarchar(100)=null,  
@tag_master_selected_id nvarchar(100)=null                   
)                                          
                              
AS                                          
                              
BEGIN                                         
                    
 declare @result int                        
 SET NOCOUNT ON;                                       
                              
 set @result=1                                     
 if @language_master_id = 0                               
 begin                              
  set @language_master_id=1                              
 end                      
                     
                     
                              
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                      
 begin                
 set @result=0                       
 end                
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)                  
 begin                
 set @result=1                  
 end                
 else                
 begin                                          
                             
 update content set               
 cont_title=@title, cont_parent_id =@parent_id, Template_Master_ID =@Template_Master_ID, Content_Type_ID = @Content_Type_ID,              
 Template_Type_ID = @Template_Type_ID, cont_hmpg_title  =@hmpg_title, cont_intro = @intro, cont_hmpg_intro = @hmpg_intro,              
 [content] = @content, cont_pagename =  @pagename ,  cont_displaydate =@displaydate,  cont_window_title =  @window_title,                
 cont_sequence = @sequence,  cont_external_url =@external_url,  cont_IsExternal = @IsExternal,  cont_top_icon = @top_icon,              
 cont_metatag = @metatag, cont_metadesc = @metadesc, cont_metaexpiry = @metaexpiry,  cont_status = @status,               
 cont_updatedt= (Case @status when 1 then getdate() else null end),              
 cont_publishuserid =@userid, cont_publishdate = (Case @status when 2 then getdate() else null end),                    
    language_master_id =@language_master_id,cont_lang_groupid =@lang_groupid,Geography_ID = @Geography_ID,
	cont_ByLine = @ByLine, Cont_publication = @publication,isSearch = @isSearch,cont_search_url = @search_url, 
 cont_breadcrumb_title=@breadcrumb_title, banner_title=@banner_title, business_id =@business_id ,                  
 Hmpg_thumbnail_Media_id = @Hmpg_thumbnail_Media_id ,Hmpg_thumbnail_alt_text = @Hmpg_thumbnail_alt_text,              
 Small_icon_Media_id = @Small_icon_Media_id,Small_icon_alt_text = @Small_icon_alt_text,              
 Masthead_image_Media_id = @Masthead_image_Media_id, Mobile_Masthead_image_Media_id = @Mobile_Masthead_image_Media_id,              
 Masthead_alt_text = @Masthead_alt_text, Background_image_Media_id = @Background_image_Media_id,               
 Background_alt_text= @Background_alt_text,Attach_file_Media_id    = @Attach_file_Media_id  ,  
 page_schema=@page_schema, cont_section_tagid =@cont_section_tagid,   
 tag_master_selected_id =@tag_master_selected_id             
 where cont_id=@cont_Id                 
                                      
                  
  if(@language_master_id =1)                        
  begin                          
   update content set cont_lang_groupid=@cont_Id where cont_id=@cont_Id                       
  end                       
  set @result=2                         
 end                    
                
insert into context_details_history select * from context_details where  cont_id=@cont_id           
        
delete from context_details where  cont_id=@cont_id           
          
          
insert into context_details(            
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,          
 content  , File_path   , [Status] , Created_UserID , Created_Date   ,          
 Updated_UserID , Updated_Date   , Published_UserID , Published_Date   ,           
 context_template_reference_id ,  context_group_id   , cont_id  )           
          
select           
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,          
 content   , File_path   , 2 , Created_UserID , Created_Date   ,          
 Updated_UserID ,  Updated_Date   ,  @userid ,  getdate()   ,           
 context_template_reference_id ,  context_group_id   ,   cont_id           
from context_details_temp where cont_id=@cont_id and [Status] >0          
          
delete from context_details_temp where  cont_id=@cont_id               
                     
 select @result as result, @cont_Id as cont_id                                   
                              
END                                           
                              
                              
                              

GO


  
                   
                        
ALTER PROCEDURE [dbo].[Content_Reprocess_Insert]                           
(              
@cont_Id int,              
@title nvarchar(1000),                         
@parent_id int,                         
@Template_Master_ID int=null,                         
@Content_Type_ID int=null,                          
@Template_Type_ID int = null,                  
@hmpg_title nvarchar(300)=null,                          
@intro nvarchar(MAX)=null,                          
@hmpg_intro nvarchar(4000)=null,                          
@content nvarchar(MAX),                        
@pagename nvarchar(120),                         
@displaydate datetime=null,                         
@window_title nvarchar(300),                                              
@sequence int=null,                                 
@external_url nvarchar(350)=null,                        
@IsExternal int = NULL,                                              
@metatag nvarchar(500)=null,                           
@metadesc nvarchar(500)=null,    
@page_schema nvarchar(max)=null,    
@metaexpiry datetime=null,                          
@status int=null,                           
@language_master_id int,                          
@lang_groupid int,                         
@Geography_ID int=null,                          
@ByLine nvarchar(150)=null,                         
@Publication nvarchar(150)=null,                          
@top_icon int=null,                                               
@isSearch bit=null,                        
@search_url nvarchar(500) =null,                                       
@breadcrumb_title nvarchar(1000) =null,
@banner_title nvarchar(1000) = null,                          
@business_id int=null ,                        
@Hmpg_thumbnail_Media_id int=null,                      
@Hmpg_thumbnail_alt_text nvarchar(300) =null,                      
@Small_icon_Media_id int =null,                      
@Small_icon_alt_text nvarchar(300) = null,                      
@Masthead_image_Media_id int = null,                      
@Mobile_Masthead_image_Media_id int =null,                      
@Masthead_alt_text nvarchar(300) =null,                      
@Background_image_Media_id int = null,                      
@Background_alt_text nvarchar(300) =null,                      
@Attach_file_Media_id int = null,                      
@userid int=null ,  
@cont_section_tagid nvarchar(100)=null,  
@tag_master_selected_id nvarchar(100)=null                        
)                                              
                                  
AS                                              
                                  
BEGIN                                             
                        
 declare @result int ,@reprocess_id int                     
 SET NOCOUNT ON;                                           
                                  
 set @result=1                                         
 if @language_master_id = 0                                   
 begin                                  
  set @language_master_id=1                                  
 end                          
                         
                         
                                  
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                          
 begin                    
 set @result=0                           
 end                    
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)                      
 begin                    
 set @result=1                      
 end                    
 else                    
 begin                                              
                
insert into content_reprocess(cont_id, cont_title,cont_parent_id,Template_Master_ID,Content_Type_ID,Template_Type_ID,cont_hmpg_title,                
cont_intro, cont_hmpg_intro , [content], cont_pagename, cont_displaydate, cont_window_title,cont_sequence,                
cont_external_url,cont_IsExternal, cont_top_icon, cont_metatag,cont_metadesc, cont_metaexpiry, cont_status,                
cont_createuserid , cont_createdate, language_master_id, cont_lang_groupid,Geography_ID,  cont_ByLine,              
cont_breadcrumb_title, banner_title, Cont_publication, isSearch, cont_search_url,business_id, Hmpg_thumbnail_Media_id,                 
Hmpg_thumbnail_alt_text, Small_icon_Media_id, Small_icon_alt_text, Masthead_image_Media_id,                
Mobile_Masthead_image_Media_id, Masthead_alt_text, Background_image_Media_id,Background_alt_text,  
Attach_file_Media_id,page_schema,cont_section_tagid,tag_master_selected_id)                         
values                 
 (@cont_Id, @title,  @parent_id,  @Template_Master_ID, @Content_Type_ID,  @Template_Type_ID,   @hmpg_title,  @intro,   @hmpg_intro,                  
   @content,  @pagename ,  @displaydate,     @window_title,    @sequence,   @external_url,  @IsExternal,  @top_icon,                  
   @metatag,  @metadesc,   @metaexpiry,    @status,  @userid,   getdate() , @language_master_id, @lang_groupid, @Geography_ID, @ByLine,              
   @breadcrumb_title, @banner_title, @publication,   @isSearch,  @search_url,  @business_id , @Hmpg_thumbnail_Media_id ,  @Hmpg_thumbnail_alt_text,                  
   @Small_icon_Media_id,   @Small_icon_alt_text,    @Masthead_image_Media_id,   @Mobile_Masthead_image_Media_id,                
    @Masthead_alt_text,   @Background_image_Media_id,                   
  @Background_alt_text,      @Attach_file_Media_id ,@page_schema ,@cont_section_tagid,@tag_master_selected_id  )                
                                          
   set @reprocess_id=@@IDENTITY                
                   
  if(@language_master_id =1)                            
  begin                              
   update content_reprocess set cont_lang_groupid=@cont_Id where Id=@reprocess_id                           
  end         
        
    update context_details_reprocess set [Status]=2 where cont_id=cont_id and [Status] =1            
  set @result=2                             
 end                        
                      
 select @result as result, @cont_id as cont_id                                       
                                  
END                                               
                                  

GO


    
    
      
                          
                          
ALTER PROCEDURE [dbo].[Content_Reprocess_Save]                             
(                              
@cont_Id int,                    
@title nvarchar(1000),                           
@parent_id int,                           
@Template_Master_ID int=null,                           
@Content_Type_ID int=null,                            
@Template_Type_ID int = null,                    
@hmpg_title nvarchar(300)=null,                            
@intro nvarchar(MAX)=null,                            
@hmpg_intro nvarchar(4000)=null,                            
@content nvarchar(MAX),                          
@pagename nvarchar(120),                           
@displaydate datetime=null,                           
@window_title nvarchar(300),                                                
@sequence int=null,                                   
@external_url nvarchar(350)=null,                          
@IsExternal int = NULL,                                                
@metatag nvarchar(500)=null,                             
@metadesc nvarchar(500)=null,    
@page_schema nvarchar(max)=null,    
@metaexpiry datetime=null,                            
@status int=null,                             
@language_master_id int,                            
@lang_groupid int,                           
@Geography_ID int=null,                            
@ByLine nvarchar(150)=null,                           
@Publication nvarchar(150)=null,                            
@top_icon int=null,                                                 
@isSearch bit=null,                          
@search_url nvarchar(500) =null,                                         
@breadcrumb_title nvarchar(1000) =null,
@banner_title nvarchar(1000) = null,                            
@business_id int=null ,                          
@Hmpg_thumbnail_Media_id int=null,                        
@Hmpg_thumbnail_alt_text nvarchar(300) =null,                        
@Small_icon_Media_id int =null,                        
@Small_icon_alt_text nvarchar(300) = null,                        
@Masthead_image_Media_id int = null,                        
@Mobile_Masthead_image_Media_id int =null,                        
@Masthead_alt_text nvarchar(300) =null,                        
@Background_image_Media_id int = null,                        
@Background_alt_text nvarchar(300) =null,                        
@Attach_file_Media_id int = null,                        
@userid int=null,  
@cont_section_tagid nvarchar(100)=null,  
@tag_master_selected_id nvarchar(100)=null                                
)                                                
                                    
AS                                                
                                    
BEGIN                                               
                          
 declare @result int                              
 SET NOCOUNT ON;                                             
                                    
 set @result=1                                           
 if @language_master_id = 0                                     
 begin                                    
  set @language_master_id=1                                    
 end                            
                           
                           
                                    
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                            
 begin                      
 set @result=0                             
 end                      
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)                        
 begin                      
 set @result=1                        
 end                      
 else                      
 begin                                                
                                   
 update content_reprocess set                     
 cont_title=@title, cont_parent_id =@parent_id, Template_Master_ID =@Template_Master_ID, Content_Type_ID = @Content_Type_ID,                    
 Template_Type_ID = @Template_Type_ID, cont_hmpg_title  =@hmpg_title, cont_intro = @intro, cont_hmpg_intro = @hmpg_intro,                  
 [content] = @content, cont_pagename =  @pagename ,  cont_displaydate =@displaydate,  cont_window_title =  @window_title,                      
 cont_sequence = @sequence,  cont_external_url =@external_url,  cont_IsExternal = @IsExternal,  cont_top_icon = @top_icon,                    
 cont_metatag = @metatag, cont_metadesc = @metadesc, cont_metaexpiry = @metaexpiry,  cont_status = @status,                     
 cont_updatedt=   getdate(),  language_master_id =@language_master_id,cont_lang_groupid =@lang_groupid,            
 Geography_ID = @Geography_ID,cont_ByLine = @ByLine, cont_breadcrumb_title= @breadcrumb_title, banner_title=@banner_title,                  
 Cont_publication = @publication,isSearch = @isSearch,cont_search_url = @search_url, business_id =@business_id ,                        
 Hmpg_thumbnail_Media_id = @Hmpg_thumbnail_Media_id ,Hmpg_thumbnail_alt_text = @Hmpg_thumbnail_alt_text,                    
 Small_icon_Media_id = @Small_icon_Media_id,Small_icon_alt_text = @Small_icon_alt_text,                    
 Masthead_image_Media_id = @Masthead_image_Media_id, Mobile_Masthead_image_Media_id = @Mobile_Masthead_image_Media_id,                    
 Masthead_alt_text = @Masthead_alt_text, Background_image_Media_id = @Background_image_Media_id,                     
 Background_alt_text= @Background_alt_text,Attach_file_Media_id    = @Attach_file_Media_id  ,  
 page_schema= @page_schema,  cont_section_tagid =@cont_section_tagid,   
 tag_master_selected_id =@tag_master_selected_id                   
 where cont_id=@cont_Id                       
                                            
                        
  if(@language_master_id =1)                              
  begin                                
   update content_reprocess set cont_lang_groupid=@cont_Id where cont_id=@cont_Id                             
  end               
  update context_details_reprocess set  [status]=2 where cont_id=@cont_id  and [Status] =1         
  set @result=2                               
 end                         
 select @result as result, @cont_Id as cont_id                                         
                                    
END                                                 

GO


    
    
                        
ALTER PROCEDURE [dbo].[Content_Reprocess_Republished]                             
(                              
@cont_Id int,                    
@title nvarchar(1000),                           
@parent_id int,                           
@Template_Master_ID int=null,                           
@Content_Type_ID int=null,                            
@Template_Type_ID int = null,                    
@hmpg_title nvarchar(300)=null,                            
@intro nvarchar(MAX)=null,                            
@hmpg_intro nvarchar(4000)=null,                            
@content nvarchar(MAX),                          
@pagename nvarchar(120),                           
@displaydate datetime=null,                           
@window_title nvarchar(300),                                                
@sequence int=null,                                   
@external_url nvarchar(350)=null,                          
@IsExternal int = NULL,                                                
@metatag nvarchar(500)=null,                             
@metadesc nvarchar(500)=null,       
@page_schema nvarchar(max)=null,    
@metaexpiry datetime=null,                            
@status int=null,                             
@language_master_id int,                            
@lang_groupid int,                           
@Geography_ID int=null,                            
@ByLine nvarchar(150)=null,                           
@Publication nvarchar(150)=null,                            
@top_icon int=null,                                                 
@isSearch bit=null,                          
@search_url nvarchar(500) =null,                                         
@breadcrumb_title nvarchar(1000) =null,
@banner_title nvarchar(1000) = null,                            
@business_id int=null ,                          
@Hmpg_thumbnail_Media_id int=null,                        
@Hmpg_thumbnail_alt_text nvarchar(300) =null,                        
@Small_icon_Media_id int =null,                        
@Small_icon_alt_text nvarchar(300) = null,                        
@Masthead_image_Media_id int = null,                        
@Mobile_Masthead_image_Media_id int =null,                        
@Masthead_alt_text nvarchar(300) =null,                        
@Background_image_Media_id int = null,                        
@Background_alt_text nvarchar(300) =null,                        
@Attach_file_Media_id int = null,                        
@userid int=null,  
@cont_section_tagid nvarchar(100)=null,  
@tag_master_selected_id nvarchar(100)=null                                  
)                                                
                                    
AS                                                
                                    
BEGIN                                               
                          
 declare @result int                              
 SET NOCOUNT ON;                                             
                                    
 set @result=1                                           
 if @language_master_id = 0                                     
 begin                                    
  set @language_master_id=1                                    
 end                            
                           
                           
                                    
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                            
 begin                      
 set @result=0                             
 end                      
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)                        
 begin                      
 set @result=1                        
 end                      
 else                      
 begin                    
             
 insert into content_history             
 select * from content where cont_id=@cont_Id            
                                   
 update content set                     
 cont_title=@title, cont_parent_id =@parent_id, Template_Master_ID =@Template_Master_ID, Content_Type_ID = @Content_Type_ID,                    
 Template_Type_ID = @Template_Type_ID, cont_hmpg_title  =@hmpg_title, cont_intro = @intro, cont_hmpg_intro = @hmpg_intro,                    
 [content] = @content, cont_pagename =  @pagename ,  cont_displaydate =@displaydate,  cont_window_title =  @window_title,                      
 cont_sequence = @sequence,  cont_external_url =@external_url,  cont_IsExternal = @IsExternal,  cont_top_icon = @top_icon,                    
 cont_metatag = @metatag, cont_metadesc = @metadesc, cont_metaexpiry = @metaexpiry,  cont_status = @status,                     
 cont_update_usrid=@userid, cont_updatedt= getdate(),  cont_publishuserid =@userid, cont_publishdate = getdate(),                          
    language_master_id =@language_master_id,cont_lang_groupid =@lang_groupid,Geography_ID = @Geography_ID,cont_ByLine = @ByLine,                    
 Cont_publication = @publication,isSearch = @isSearch,cont_search_url = @search_url,cont_breadcrumb_title=@breadcrumb_title, banner_title=@banner_title,
 business_id =@business_id , Hmpg_thumbnail_Media_id = @Hmpg_thumbnail_Media_id ,Hmpg_thumbnail_alt_text = @Hmpg_thumbnail_alt_text,                    
 Small_icon_Media_id = @Small_icon_Media_id,Small_icon_alt_text = @Small_icon_alt_text,                    
 Masthead_image_Media_id = @Masthead_image_Media_id, Mobile_Masthead_image_Media_id = @Mobile_Masthead_image_Media_id,                    
 Masthead_alt_text = @Masthead_alt_text, Background_image_Media_id = @Background_image_Media_id,                     
 Background_alt_text= @Background_alt_text,Attach_file_Media_id    = @Attach_file_Media_id  ,  
 page_schema =@page_schema,  cont_section_tagid =@cont_section_tagid,   
 tag_master_selected_id =@tag_master_selected_id         
    
                  
 where cont_id=@cont_Id                       
                                            
                        
  if(@language_master_id =1)                              
  begin                                
   update content set cont_lang_groupid=@cont_Id where cont_id=@cont_Id                             
  end                             
  set @result=2        
          
                      
insert into context_details_history select * from context_details where  cont_id=@cont_id                 
              
delete from context_details where  cont_id=@cont_id                 
                
                
insert into context_details(                  
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,                
 content  , File_path   , [Status] , Created_UserID , Created_Date   ,                
 Updated_UserID , Updated_Date   , Published_UserID , Published_Date   ,                 
 context_template_reference_id ,  context_group_id   , cont_id  )                 
                
select                 
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,                
 content   , File_path   , 2 , Created_UserID , Created_Date   ,                
  @userid  ,  getdate()   ,  @userid ,  getdate()   ,                 
 context_template_reference_id ,  context_group_id   ,   cont_id                 
from context_details_reprocess where cont_id=@cont_id and [Status] > 0               
                
delete from context_details_reprocess where  cont_id=@cont_id                     
          
delete from content_reprocess where cont_id=@cont_id         
          
        
 end                          
                 
          
 select @result as result, @cont_Id as cont_id                                         
                                    
END                                                 

GO


ALTER PROCEDURE [dbo].[Content_Republished]          
(@id int,          
 @userid int                             
)                                                  
                                      
AS                                                  
                                      
BEGIN                              
 declare @result int, @pagename nvarchar(120), @cont_Id int,                             
@title nvarchar(1000),@parent_id int,@Template_Master_ID int,                             
@Content_Type_ID int, @Template_Type_ID int, @hmpg_title nvarchar(300),                              
@intro nvarchar(MAX),@hmpg_intro nvarchar(4000), @content nvarchar(MAX),                               
@displaydate datetime,@window_title nvarchar(300), @sequence int,                                     
@external_url nvarchar(350), @IsExternal int,@metatag nvarchar(500),                               
@metadesc nvarchar(500),@metaexpiry datetime,@status int,                               
@language_master_id int, @lang_groupid int, @Geography_ID int,                              
@ByLine nvarchar(150), @Publication nvarchar(150), @top_icon int,                                                   
@isSearch bit, @search_url nvarchar(500) , @breadcrumb_title nvarchar(1000),
@banner_title nvarchar(1000),                              
@business_id int ,  @Hmpg_thumbnail_Media_id int,@Hmpg_thumbnail_alt_text nvarchar(300) ,                          
@Small_icon_Media_id int , @Small_icon_alt_text nvarchar(300) ,                          
@Masthead_image_Media_id int , @Mobile_Masthead_image_Media_id int ,                          
@Masthead_alt_text nvarchar(300) ,  @Background_image_Media_id int ,                          
@Background_alt_text nvarchar(300) , @Attach_file_Media_id int ,@page_schema nvarchar(max)=null            
,@cont_section_tagid nvarchar(100) ,@tag_master_selected_id nvarchar(100)                                             
                                      
 set @result=1                                             
 select @cont_Id=cont_id ,          
 @title=cont_title, @parent_id= cont_parent_id , @Template_Master_ID = Template_Master_ID ,@Content_Type_ID = Content_Type_ID ,                      
 @Template_Type_ID = Template_Type_ID , @hmpg_title =cont_hmpg_title  , @intro =cont_intro , @hmpg_intro =cont_hmpg_intro  ,                      
 @content = [content]  , @pagename = cont_pagename ,@displaydate = cont_displaydate, @window_title= cont_window_title  ,                        
 @sequence = cont_sequence , @external_url = cont_external_url, @IsExternal = cont_IsExternal , @top_icon = cont_top_icon ,                      
 @metatag = cont_metatag  , @metadesc = cont_metadesc  , @metaexpiry = cont_metaexpiry  ,@status =  2 ,           
  @language_master_id= language_master_id , @lang_groupid = cont_lang_groupid ,@breadcrumb_title=cont_breadcrumb_title, @banner_title=banner_title,
  @Geography_ID =Geography_ID  , @ByLine = cont_ByLine,  @publication =Cont_publication,@isSearch = isSearch , @search_url =cont_search_url ,           
 @business_id = business_id ,@Hmpg_thumbnail_Media_id = Hmpg_thumbnail_Media_id,                          
 @Hmpg_thumbnail_alt_text  =  Hmpg_thumbnail_alt_text , @Small_icon_Media_id = Small_icon_Media_id,                     
  @Small_icon_alt_text = Small_icon_alt_text  , @Masthead_image_Media_id = Masthead_image_Media_id,                      
  @Mobile_Masthead_image_Media_id =   Mobile_Masthead_image_Media_id  ,                      
 @Masthead_alt_text = Masthead_alt_text ,@Background_image_Media_id = Background_image_Media_id  ,                       
 @Background_alt_text = Background_alt_text  ,@Attach_file_Media_id = Attach_file_Media_id  ,  
 @page_schema = page_schema, @cont_section_tagid = cont_section_tagid ,  
 @tag_master_selected_id =  tag_master_selected_id         
 from content_reprocess  where Id=@id           
                                      
 if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=1 and cont_id <> @cont_Id)                           
 begin                        
 set @result=0                               
 end                        
 else if exists(select cont_pagename from content where  cont_pagename=@pagename and cont_status=2 and cont_id <> @cont_Id)          
 begin                        
 set @result=1                          
 end          
 else                        
 begin                      
               
 insert into content_history               
 select * from content where cont_id=@cont_Id              
                        
 update content set                       
 cont_title=@title, cont_parent_id =@parent_id, Template_Master_ID =@Template_Master_ID, Content_Type_ID = @Content_Type_ID,                      
 Template_Type_ID = @Template_Type_ID, cont_hmpg_title  =@hmpg_title, cont_intro = @intro, cont_hmpg_intro = @hmpg_intro,                      
 [content] = @content, cont_pagename =  @pagename ,  cont_displaydate =@displaydate,  cont_window_title =  @window_title,                        
 cont_sequence = @sequence,  cont_external_url =@external_url,  cont_IsExternal = @IsExternal,  cont_top_icon = @top_icon,                      
 cont_metatag = @metatag, cont_metadesc = @metadesc, cont_metaexpiry = @metaexpiry,  cont_status = @status,                       
 cont_updatedt= getdate(),  cont_publishuserid =@userid, cont_publishdate = getdate(),                            
    language_master_id =@language_master_id,cont_lang_groupid =@lang_groupid,Geography_ID = @Geography_ID,cont_ByLine = @ByLine,                      
 Cont_publication = @publication,isSearch = @isSearch,cont_search_url = @search_url,cont_breadcrumb_title=@breadcrumb_title, banner_title=@banner_title,
 business_id =@business_id ,  Hmpg_thumbnail_Media_id = @Hmpg_thumbnail_Media_id ,Hmpg_thumbnail_alt_text = @Hmpg_thumbnail_alt_text,                      
 Small_icon_Media_id = @Small_icon_Media_id,Small_icon_alt_text = @Small_icon_alt_text,                      
 Masthead_image_Media_id = @Masthead_image_Media_id, Mobile_Masthead_image_Media_id = @Mobile_Masthead_image_Media_id,                      
 Masthead_alt_text = @Masthead_alt_text, Background_image_Media_id = @Background_image_Media_id,                       
 Background_alt_text= @Background_alt_text,Attach_file_Media_id    = @Attach_file_Media_id  ,   
 page_schema = @page_schema, cont_section_tagid = @cont_section_tagid, tag_master_selected_id = @tag_master_selected_id                     
 where cont_id=@cont_Id                         
                                              
                          
  if(@language_master_id =1)                                
  begin                                  
   update content set cont_lang_groupid=@cont_Id where cont_id=@cont_Id                               
  end                               
  set @result=2               
          
                    
insert into context_details_history select * from context_details where  cont_id=@cont_id                   
                
delete from context_details where  cont_id=@cont_id                   
                  
                  
insert into context_details(                    
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,                  
 content  , File_path   , [Status] , Created_UserID , Created_Date   ,                  
 Updated_UserID , Updated_Date   , Published_UserID , Published_Date   ,                   
 context_template_reference_id ,  context_group_id   , cont_id  )                   
                  
select                   
 Language_Master_ID , context_master_id , context_field_id , context_reference_id ,                  
 content   , File_path   , 2 , Created_UserID , Created_Date   ,                  
  @userid  ,  getdate()   ,  @userid ,  getdate()   ,                   
 context_template_reference_id ,  context_group_id   ,   cont_id                   
from context_details_reprocess where cont_id=@cont_id and [Status]= 2                
                  
delete from context_details_reprocess where  cont_id=@cont_id                       
            
delete from content_reprocess where cont_id=@cont_id                  
            
 end                            
                
            
 select @result as result, @cont_Id as cont_id , @title as cont_title, @pagename as pagename             
           
 END 

GO

