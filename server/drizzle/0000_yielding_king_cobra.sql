CREATE TYPE "public"."report_status" AS ENUM('draft', 'shared');--> statement-breakpoint
CREATE TYPE "public"."user_role" AS ENUM('radiologist', 'doctor', 'patient');--> statement-breakpoint
CREATE TABLE "cases" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"patient_id" uuid NOT NULL,
	"radiologist_id" uuid NOT NULL,
	"assigned_doctor_id" uuid,
	"file_id" text NOT NULL,
	"original_filename" text,
	"original_url" text NOT NULL,
	"highlighted_overlay_url" text,
	"gradcam_overlay_url" text,
	"segmented_url" text,
	"depth_map_url" text,
	"glb_url" text,
	"obj_url" text,
	"classification" text NOT NULL,
	"abnormality_score" double precision NOT NULL,
	"highlight_source" text,
	"length_mm" double precision,
	"width_mm" double precision,
	"breadth_est_mm" double precision,
	"area_mm2" double precision,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "doctor_suggestions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" uuid NOT NULL,
	"doctor_id" uuid NOT NULL,
	"suggestion_text" text NOT NULL,
	"recommended_next_steps" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "radiologist_reports" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"case_id" uuid NOT NULL,
	"radiologist_id" uuid NOT NULL,
	"structured_findings_json" jsonb,
	"llm_narrative_report" text,
	"radiologist_notes" text,
	"status" "report_status" DEFAULT 'draft' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "radiologist_reports_case_id_unique" UNIQUE("case_id")
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" text NOT NULL,
	"email" text NOT NULL,
	"password_hash" text NOT NULL,
	"role" "user_role" NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
ALTER TABLE "cases" ADD CONSTRAINT "cases_patient_id_users_id_fk" FOREIGN KEY ("patient_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cases" ADD CONSTRAINT "cases_radiologist_id_users_id_fk" FOREIGN KEY ("radiologist_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cases" ADD CONSTRAINT "cases_assigned_doctor_id_users_id_fk" FOREIGN KEY ("assigned_doctor_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "doctor_suggestions" ADD CONSTRAINT "doctor_suggestions_case_id_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."cases"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "doctor_suggestions" ADD CONSTRAINT "doctor_suggestions_doctor_id_users_id_fk" FOREIGN KEY ("doctor_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "radiologist_reports" ADD CONSTRAINT "radiologist_reports_case_id_cases_id_fk" FOREIGN KEY ("case_id") REFERENCES "public"."cases"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "radiologist_reports" ADD CONSTRAINT "radiologist_reports_radiologist_id_users_id_fk" FOREIGN KEY ("radiologist_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;