import { z } from 'zod';

// Ratings outside this range are almost certainly typos, not real Elo
// numbers. FIDE's own scale bottoms out around 1000 for rated players,
// but we allow lower so local/club organizers can enter beginners.
const MIN_RATING = 0;
const MAX_RATING = 3500;

export const playerSchema = z.object({
	name: z
		.string()
		.trim()
		.min(2, 'Name must be at least 2 characters')
		.max(80, 'Name is too long'),
	email: z
		.string()
		.trim()
		.email('Enter a valid email address')
		.optional()
		.or(z.literal('')),
	rating: z.coerce
		.number({ message: 'Rating must be a number' })
		.int('Rating must be a whole number')
		.min(MIN_RATING, `Rating can't be negative`)
		.max(MAX_RATING, `That rating looks too high — double check it`)
});

export type PlayerFormData = z.infer<typeof playerSchema>;
