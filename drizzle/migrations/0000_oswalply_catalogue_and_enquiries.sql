CREATE TABLE public.site_pages (
  slug text PRIMARY KEY,
  title text NOT NULL,
  description text NOT NULL,
  content jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_published boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.site_pages TO anon;
GRANT ALL ON public.site_pages TO service_role;
ALTER TABLE public.site_pages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read published Oswalply pages"
  ON public.site_pages FOR SELECT TO anon
  USING (is_published = true);

CREATE TABLE public.catalog_categories (
  slug text PRIMARY KEY,
  title text NOT NULL,
  tagline text NOT NULL,
  description text NOT NULL,
  range_text text NOT NULL,
  brand_names text[] NOT NULL DEFAULT ARRAY[]::text[],
  browse_items text[] NOT NULL DEFAULT ARRAY[]::text[],
  filters text[] NOT NULL DEFAULT ARRAY[]::text[],
  why_choose text NOT NULL,
  faqs jsonb NOT NULL DEFAULT '[]'::jsonb,
  cta_label text NOT NULL,
  sort_order integer NOT NULL,
  is_published boolean NOT NULL DEFAULT true
);
GRANT SELECT ON public.catalog_categories TO anon;
GRANT ALL ON public.catalog_categories TO service_role;
ALTER TABLE public.catalog_categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read published Oswalply categories"
  ON public.catalog_categories FOR SELECT TO anon
  USING (is_published = true);

CREATE TABLE public.catalog_ranges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_slug text NOT NULL REFERENCES public.catalog_categories(slug) ON DELETE CASCADE,
  name text NOT NULL,
  brand text,
  range_details text NOT NULL,
  sort_order integer NOT NULL,
  is_published boolean NOT NULL DEFAULT true,
  UNIQUE (category_slug, brand, name)
);
GRANT SELECT ON public.catalog_ranges TO anon;
GRANT ALL ON public.catalog_ranges TO service_role;
ALTER TABLE public.catalog_ranges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read published Oswalply ranges"
  ON public.catalog_ranges FOR SELECT TO anon
  USING (
    is_published = true
    AND EXISTS (
      SELECT 1 FROM public.catalog_categories AS categories
      WHERE categories.slug = category_slug AND categories.is_published = true
    )
  );

CREATE TABLE public.project_enquiries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  mobile_number text NOT NULL,
  email text,
  company text,
  project_location text NOT NULL,
  requirements text NOT NULL,
  attachment_path text,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.project_enquiries TO service_role;
ALTER TABLE public.project_enquiries ENABLE ROW LEVEL SECURITY;

INSERT INTO public.site_pages (slug, title, description, content) VALUES
('home', 'Oswalply | Plywood, Laminates, Hardware & Kitchens', 'Explore plywood, boards, laminates, veneers, hardware and kitchen products at Oswalply. Browse the catalogue and request a project quote.', $$
{"hero_title":"From the first sheet to the final fitting","hero_body":"Explore plywood, boards, decorative surfaces and hardware for homes and commercial interiors. Find the fittings that make a kitchen work, the finish that suits a room and the materials that bring a furniture drawing to life.","explore_button":"Explore Products","quote_button":"Get a Quote","browse_title":"Browse by category","projects_title":"What are you working on?","project_types":[{"title":"Kitchen renovation","description":"Bring your cabinet layout, storage needs and appliance sizes into one enquiry."},{"title":"Custom furniture","description":"Source boards, decorative finishes and fittings from your furniture drawing or cutting list."},{"title":"Commercial interiors","description":"Share a material schedule for your office, showroom or other fit-out."}],"requirements_title":"Have a drawing or material list?","requirements_body":"Send us your preferred brands, sizes and quantities. If you’re still deciding, include a sketch, reference photo or drawing so we can understand what you need.","requirements_button":"Send Your Requirements"}
$$::jsonb),
('products', 'Products | Oswalply', 'Browse Oswalply products by category or brand, search ranges, and enquire about price and availability.', $$
{"title":"Find products for your project","description":"Browse by category or brand. Open a product to see the information you need to compare options, then enquire about price and availability.","search_placeholder":"Search products, brands or model numbers","empty_title":"No products match these filters.","empty_description":"Try a different search or clear your filters."}
$$::jsonb),
('brands', 'Brands | Oswalply', 'Browse the brands behind Oswalply plywood, fittings, laminates, kitchen products and interior materials.', $$
{"title":"Browse the brands behind your project","description":"Looking for a particular board, fitting, laminate or appliance? Explore our catalogue by brand. If you have a model number or design code, include it in your enquiry.","button":"View Products by Brand"}
$$::jsonb),
('about', 'About Us | Oswalply', 'Materials for homes, furniture and commercial interiors from Oswalply.', $$
{"title":"Materials for homes, furniture and commercial interiors","description":"Oswalply brings together plywood, boards, decorative surfaces, architectural hardware and kitchen products for homeowners, designers, carpenters and contractors. Whether you’re choosing finishes for one room or sourcing from a detailed material schedule, you can browse by category or brand and send one enquiry for the products you need.","button":"Explore the Catalogue"}
$$::jsonb),
('project-enquiries', 'Project Enquiries | Oswalply', 'Share your project requirements, preferred brands, product codes, sizes and quantities with Oswalply.', $$
{"title":"One enquiry for your full material list","description":"Share your project requirements, whether it’s a single product, a home renovation or a commercial fit-out. Add preferred brands, product codes, sizes and quantities where available.","fields":{"name":"Name","mobile":"Mobile Number","email":"Email (optional)","company":"Company (optional)","location":"Project Location","requirements":"Requirements","attachment":"Upload Material List or Drawing (optional)"},"submit_button":"Request a Quote","success_message":"Thank you. Your enquiry has been received.","error_message":"Your enquiry could not be sent. Please try again or use the contact details on our Contact page.","privacy_notice":"Add the client-approved Privacy Policy before collecting enquiry details."}
$$::jsonb),
('contact', 'Contact | Oswalply', 'Let’s talk about what you need. Contact Oswalply about a board, finish, fitting or project requirement.', $$
{"title":"Let’s talk about what you need","description":"Looking for a particular board, finish or fitting? Contact Oswalply with your requirements. If you’re matching an existing product, include a photo or model number.","demo_details":true,"address":"Demo showroom: 14 Design Avenue, Sector 18, Gurugram, Haryana, India","phone":"+91 00000 00000","whatsapp":"+91 00000 00000","email":"hello@oswalply.example","hours":"Monday–Saturday, 10:00 am–7:00 pm","map_url":"https://maps.google.com/?q=14+Design+Avenue+Sector+18+Gurugram"}
$$::jsonb),
('footer', 'Oswalply', 'Plywood, decorative surfaces, hardware and kitchen products for residential and commercial interiors.', $$
{"description":"Plywood, decorative surfaces, hardware and kitchen products for residential and commercial interiors.","links":["Products","Brands","Project Enquiries","About Us","Contact"]}
$$::jsonb);

INSERT INTO public.catalog_categories
  (slug, title, tagline, description, range_text, brand_names, browse_items, filters, why_choose, faqs, cta_label, sort_order)
VALUES
('plywood-boards', 'Plywood & Boards', 'Choose the right board for the job', 'Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.', 'Browse plywood for furniture and cabinetry, MDF for applications such as painted or routed panels, and cement sheets for projects where the specific product is suitable for the intended installation.', ARRAY['SRG','Stera','Reliance Relwood','Action TESA','SHERA'], ARRAY[]::text[], ARRAY['Board Type','Brand','Grade','Thickness','Sheet Size'], 'Compare plywood, MDF and cement sheets in one catalogue. Send one material list covering board grades, thicknesses and quantities, along with any laminates or fittings you need for the same job.', $$[{"question":"What details should I send for a plywood quote?","answer":"Share the application, preferred grade, sheet size, thickness and quantity. Include the brand or product code if it has already been specified."},{"question":"Can I enquire about plywood and MDF together?","answer":"Yes. Include both in your material list and identify what each board will be used for, such as cabinet bodies, shutters or decorative panels."},{"question":"How do I enquire about cement sheets for my project?","answer":"Tell us where the sheets will be installed and share any specified thickness or product code. Check the selected sheet’s manufacturer guidance for suitability and installation."}]$$::jsonb, 'Get a Board Quote', 1),
('hardware-accessories', 'Hardware & Accessories', 'Make every door and drawer work the way it should', 'Cabinet fittings, locks, handles and hardware for everyday use.', 'Explore cabinet fittings, drawer hardware, handles, locks and door fittings. Compare dimensions, finish and mounting details to find the right fit for a new installation or replacement.', ARRAY['Hettich','Ozone','Kich','Godrej','Flora','Labacha'], ARRAY[]::text[], ARRAY['Hardware Type','Brand','Finish','Size','Application'], 'Browse handles and the fittings behind them in the same catalogue. If you’re replacing an existing fitting, you can send photos and measurements with your enquiry.', $$[{"question":"What should I measure before replacing a handle?","answer":"Measure from the centre of one screw hole to the centre of the other. Send that measurement with a photo and your preferred finish."},{"question":"Can I enquire about a replacement hinge from a photo?","answer":"Yes. Include a photo of the hinge with the door open, the brand or model markings if visible, and the door thickness if available."},{"question":"What should I compare when selecting drawer runners?","answer":"Check cabinet depth, runner length, opening travel, load rating and closing mechanism against the selected model’s specifications."}]$$::jsonb, 'Enquire About Hardware', 2),
('modular-kitchens-appliances', 'Modular Kitchens & Appliances', 'Plan a kitchen around how you cook', 'Plan cabinetry, fittings and appliances together.', 'Explore Sleek modular kitchens by Asian Paints, along with cabinet fittings, storage options and kitchen appliances. Start with the room layout, then consider where you prep, cook and store the things you use most.', ARRAY['Sleek by Asian Paints'], ARRAY['Modular Kitchens','Storage & Organisers','Kitchen Hardware','Appliances'], ARRAY['Product Type','Brand','Cabinet Width','Finish','Installation Type'], 'Bring your cabinetry, storage and appliance requirements into one enquiry. Share your kitchen plan so you can consider cabinet openings, drawer space and appliance dimensions together.', $$[{"question":"What should I send for a modular kitchen enquiry?","answer":"Share a drawing or room measurements, photos if available, preferred finishes and the appliances you plan to use."},{"question":"Can I enquire about fittings for an existing kitchen?","answer":"Yes. Send cabinet dimensions and photos of the units you want to update, along with the fittings or accessories you’re looking for."},{"question":"When should I select built-in appliances?","answer":"Shortlist the appliance models before finalising cabinet openings. Check the manufacturer’s installation dimensions, ventilation and access requirements for each model."}]$$::jsonb, 'Send Your Kitchen Plan', 3),
('laminates', 'Laminates', 'Find a finish that works with the whole room', 'Explore colours, patterns and textures for furniture and interiors.', 'Explore laminate colours, patterns and textures for furniture, cabinetry and panelling. Compare a shortlisted sample with your flooring, wall colour and hardware in the room’s lighting.', ARRAY['Green','Advance','Century','Overlay','Hom Mica','Leather Art','Euro Pratik','Gloirio','Glo'], ARRAY[]::text[], ARRAY['Brand','Colour','Pattern','Finish','Thickness'], 'Compare designs across multiple laminate brands. Send a single enquiry for your shortlisted laminate codes and the boards or fittings you need alongside them.', $$[{"question":"How do I enquire about a specific laminate?","answer":"Send the brand, design code, finish and quantity. Include a photo of the sample label if you have one."},{"question":"Can I use the website image to finalise a colour?","answer":"Use website images to shortlist options. Ask to see a physical sample before finalising, as colour and texture can look different on screen."},{"question":"What information helps when matching an existing laminate?","answer":"The original brand and design code are the best starting points. Send a close-up photo and mention whether matching the colour, texture or both matters most."}]$$::jsonb, 'Explore Laminates', 4),
('veneers', 'Veneers', 'Bring natural wood grain into your interiors', 'Discover natural wood grain for panelling, furniture and feature surfaces.', 'Explore veneer from Timex, Green and Gracious for furniture, wall panels and feature surfaces. Compare the grain and tone you want, especially across adjacent panels or doors.', ARRAY['Timex','Green','Gracious'], ARRAY[]::text[], ARRAY['Brand','Wood Tone','Grain Pattern','Sheet Size'], 'Compare veneer ranges by grain and tone, then enquire with the panel sizes and layout. For adjoining panels, use the same enquiry to ask about sheet matching.', $$[{"question":"Will every veneer sheet have the same appearance?","answer":"Natural wood grain and tone can vary between sheets. If the sheets will sit side by side, ask about matching before finalising your selection."},{"question":"What should I send for a veneer enquiry?","answer":"Share your preferred tone, grain, panel dimensions and approximate quantity. Include a drawing if the grain needs to run in a particular direction."},{"question":"Can I enquire using a reference photo?","answer":"Yes. Send the reference and mention which details you like, such as the colour, grain direction or level of variation."}]$$::jsonb, 'Enquire About Veneers', 5),
('soffits-profiles', 'Soffits & Profiles', 'Finish the ceiling, the edge and the join', 'Explore soffits and profiles for ceilings, joins and edges.', 'Explore VOX soffits and Koil profiles for details where surfaces meet or end. Share the installation location and a drawing or photo to help identify the product you need.', ARRAY['VOX','Koil'], ARRAY[]::text[], ARRAY['Product Type','Brand','Finish','Dimensions'], 'Browse soffits and profiles together so you can plan what happens at the edge of the installation. Include corners, joins and terminations in your enquiry.', $$[{"question":"What should I measure for a soffit enquiry?","answer":"Share the approximate area, the lengths involved and photos or a drawing showing the location and edges."},{"question":"Can I enquire about a profile using a drawing?","answer":"Yes. Include the profile shape, dimensions and intended finish, and show where it will sit against the adjoining surface."},{"question":"Can I select a soffit or profile for an outdoor location?","answer":"Tell us whether the location is indoors, sheltered or directly exposed. Check the chosen model’s manufacturer guidance for installation and exposure suitability."}]$$::jsonb, 'Enquire About Soffits & Profiles', 6),
('adhesives-tapes-fasteners', 'Adhesives, Tapes & Fasteners', 'Find the right supplies for assembly and fitting', 'Find supplies for furniture assembly and installation.', 'Browse adhesives, tapes and screws for furniture and interior installation enquiries. Share what you’re joining and where the product will be used so you can compare suitable options.', ARRAY['Pidilite Fevicol','Astral','3M','LP'], ARRAY[]::text[], ARRAY['Product Type','Brand','Application','Size or Pack Size'], 'Add adhesives, tapes and screws to the same list as your boards and hardware. Include quantities or pack sizes to get a quote that reflects the whole job.', $$[{"question":"Which adhesive or tape should I enquire about?","answer":"Tell us which two materials you’re joining, their surface finish and the environment where they’ll be used. Check the selected product’s instructions for compatibility."},{"question":"What details help identify a screw?","answer":"Send the length, diameter, head type and intended material if known. Include a photo or product code if you’re matching an existing fastener."},{"question":"Can I send a combined requirement for a site?","answer":"Yes. Include the product codes, required sizes or pack sizes, and quantities in one enquiry."}]$$::jsonb, 'Get an Installation Supplies Quote', 7),
('mattresses', 'Mattresses', 'Find the right size and feel for your bed', 'Explore King Koil mattresses by size and comfort preference.', 'Explore King Koil mattresses by bed dimensions, comfort preference and model. If you’re replacing a mattress, measure inside the bed frame before enquiring.', ARRAY['King Koil'], ARRAY[]::text[], ARRAY['Mattress Size','Comfort Preference','Model'], 'Explore the King Koil range through a dedicated catalogue section. Enquire using your actual bed dimensions and comfort preferences to narrow down the choices.', $$[{"question":"What measurements should I send?","answer":"Send the inside length and width of your bed frame. If mattress height matters for your bed design, include that measurement too."},{"question":"How can I compare mattress models?","answer":"Compare size, height and the manufacturer’s comfort description for each model. Mention whether you prefer a softer or firmer feel when you enquire."},{"question":"Can I ask about a specific King Koil model?","answer":"Yes. Send the exact model name and bed size so price and availability can be checked for that combination."}]$$::jsonb, 'Enquire About King Koil Mattresses', 8);

INSERT INTO public.catalog_ranges (category_slug, name, brand, range_details, sort_order) VALUES
('plywood-boards','Plywood','SRG','Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.',1),
('plywood-boards','Plywood','Stera','Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.',2),
('plywood-boards','Plywood','Reliance Relwood','Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.',3),
('plywood-boards','MDF','Action TESA','Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.',4),
('plywood-boards','Cement sheets','SHERA','Plywood, MDF and cement sheets for furniture, cabinetry and interior projects.',5),
('hardware-accessories','Hardware & Accessories','Hettich','Cabinet fittings, locks, handles and hardware for everyday use.',1),
('hardware-accessories','Hardware & Accessories','Ozone','Cabinet fittings, locks, handles and hardware for everyday use.',2),
('hardware-accessories','Hardware & Accessories','Kich','Cabinet fittings, locks, handles and hardware for everyday use.',3),
('hardware-accessories','Hardware & Accessories','Godrej','Cabinet fittings, locks, handles and hardware for everyday use.',4),
('hardware-accessories','Hardware & Accessories','Flora','Cabinet fittings, locks, handles and hardware for everyday use.',5),
('hardware-accessories','Hardware & Accessories','Labacha','Cabinet fittings, locks, handles and hardware for everyday use.',6),
('modular-kitchens-appliances','Modular Kitchens','Sleek by Asian Paints','Plan cabinetry, fittings and appliances together.',1),
('modular-kitchens-appliances','Storage & Organisers',NULL,'Plan cabinetry, fittings and appliances together.',2),
('modular-kitchens-appliances','Kitchen Hardware',NULL,'Plan cabinetry, fittings and appliances together.',3),
('modular-kitchens-appliances','Appliances',NULL,'Plan cabinetry, fittings and appliances together.',4),
('laminates','Laminate range','Green','Explore colours, patterns and textures for furniture and interiors.',1),
('laminates','Laminate range','Advance','Explore colours, patterns and textures for furniture and interiors.',2),
('laminates','Laminate range','Century','Explore colours, patterns and textures for furniture and interiors.',3),
('laminates','Laminate range','Overlay','Explore colours, patterns and textures for furniture and interiors.',4),
('laminates','Laminate range','Hom Mica','Explore colours, patterns and textures for furniture and interiors.',5),
('laminates','Laminate range','Leather Art','Explore colours, patterns and textures for furniture and interiors.',6),
('laminates','Laminate range','Euro Pratik','Explore colours, patterns and textures for furniture and interiors.',7),
('laminates','Laminate range','Gloirio','Explore colours, patterns and textures for furniture and interiors.',8),
('laminates','Laminate range','Glo','Explore colours, patterns and textures for furniture and interiors.',9),
('veneers','Veneer range','Timex','Discover natural wood grain for panelling, furniture and feature surfaces.',1),
('veneers','Veneer range','Green','Discover natural wood grain for panelling, furniture and feature surfaces.',2),
('veneers','Veneer range','Gracious','Discover natural wood grain for panelling, furniture and feature surfaces.',3),
('soffits-profiles','Soffits','VOX','Explore soffits and profiles for ceilings, joins and edges.',1),
('soffits-profiles','Profiles','Koil','Explore soffits and profiles for ceilings, joins and edges.',2),
('adhesives-tapes-fasteners','Fevicol','Pidilite','Find supplies for furniture assembly and installation.',1),
('adhesives-tapes-fasteners','Product range to confirm','Astral','Find supplies for furniture assembly and installation.',2),
('adhesives-tapes-fasteners','Tapes','3M','Find supplies for furniture assembly and installation.',3),
('adhesives-tapes-fasteners','Screws','LP','Find supplies for furniture assembly and installation.',4),
('mattresses','Mattresses','King Koil','Explore King Koil mattresses by size and comfort preference.',1);