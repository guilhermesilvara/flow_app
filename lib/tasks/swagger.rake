namespace :swagger do
  desc 'Generate Swagger documentation'
  task update: :environment do
    puts "Generating Swagger documentation..."
    # Force SWAGGER_DRY_RUN=0 to ensure real examples are generated if specs rely on it, 
    # though strictly for rswag:specs:swaggerize it just generates the file.
    ENV['SWAGGER_DRY_RUN'] = '0' 
    Rake::Task['rswag:specs:swaggerize'].invoke
    puts "Swagger documentation updated!"
  end
end
